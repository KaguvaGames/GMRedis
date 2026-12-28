/// Phone self-test: everything that needs no server outside the device. A small fake Redis server written in GML
/// listens on 127.0.0.1 and answers the extension's async commands and its pub/sub connection. Sync commands
/// (redis_command) can't be tried this way: they block the game's only thread, so the GML server could never answer.
global.rd_page_log = [];
port = -1;
server = -1;
for (var _p = 6399; _p < 6420 && server < 0; _p++) { server = network_create_server_raw(network_socket_tcp, _p, 8); if (server >= 0) port = _p; }
conns = {};            // socket -> { pending: [bytes], sub: bool }
counts = {};           // command name -> how many the server received
connects = 0;
store = {};
client = 0;
results = {};          // name -> redis_async_send result
raw = undefined;
statuses = [];
msgs = [];
t0 = 0;
poll_signals = 0;

// ---- the fake server ------------------------------------------------------------------------------------------------
bytes_to_string = function(_arr, _start, _len)
{
    var _b = buffer_create(_len + 1, buffer_fixed, 1);
    for (var _i = 0; _i < _len; _i++) buffer_write(_b, buffer_u8, _arr[_start + _i]);
    buffer_write(_b, buffer_u8, 0);
    buffer_seek(_b, buffer_seek_start, 0);
    var _s = buffer_read(_b, buffer_string);
    buffer_delete(_b);
    return _s;
};

// Reads "<text>\r\n" at _pos: { text, next } or undefined while incomplete
read_line = function(_arr, _pos)
{
    var _n = array_length(_arr);
    for (var _i = _pos; _i + 1 < _n; _i++) if (_arr[_i] == 13 && _arr[_i + 1] == 10) return { text: bytes_to_string(_arr, _pos, _i - _pos), next: _i + 2 };
    return undefined;
};

// One command (*N then N bulk strings): { args, next } or undefined while incomplete
parse_command = function(_arr)
{
    var _l = read_line(_arr, 0);
    if (is_undefined(_l)) return undefined;
    var _argc = real(string_delete(_l.text, 1, 1));
    var _pos = _l.next, _args = [];
    repeat (_argc)
    {
        _l = read_line(_arr, _pos);
        if (is_undefined(_l)) return undefined;
        var _len = real(string_delete(_l.text, 1, 1));
        if (_l.next + _len + 2 > array_length(_arr)) return undefined;
        array_push(_args, bytes_to_string(_arr, _l.next, _len));
        _pos = _l.next + _len + 2;
    }
    return { args: _args, next: _pos };
};

// Sends RESP: each part is a string (sent as is) or an array of bytes
send = function(_sock, _parts)
{
    var _b = buffer_create(256, buffer_grow, 1);
    for (var _i = 0; _i < array_length(_parts); _i++)
    {
        var _p = _parts[_i];
        if (is_array(_p)) { for (var _k = 0; _k < array_length(_p); _k++) buffer_write(_b, buffer_u8, _p[_k]); }
        else buffer_write(_b, buffer_text, _p);
    }
    network_send_raw(_sock, _b, buffer_tell(_b));
    buffer_delete(_b);
};
bulk = function(_s) { return "$" + string(string_byte_length(_s)) + "\r\n" + _s + "\r\n"; };
bulk_bytes = function(_arr) { return ["$" + string(array_length(_arr)) + "\r\n", _arr, "\r\n"]; };

on_command = function(_sock, _args)
{
    var _c = string_upper(_args[0]);
    counts[$ _c] = (counts[$ _c] ?? 0) + 1;
    switch (_c)
    {
        case "PING":   send(_sock, ["+PONG\r\n"]); break;
        case "ECHO":   send(_sock, [bulk(_args[1])]); break;
        case "SET":    store[$ _args[1]] = _args[2]; send(_sock, ["+OK\r\n"]); break;
        case "INCR":   store[$ _args[1]] = real(store[$ _args[1]] ?? 0) + 1; send(_sock, [":" + string(store[$ _args[1]]) + "\r\n"]); break;
        case "GET":
            if (_args[1] == "bin") send(_sock, bulk_bytes([97, 98, 0, 99, 255]));
            else if (_args[1] == "big") send(_sock, [bulk(string_repeat("x", 100000))]);
            else if (is_undefined(store[$ _args[1]])) send(_sock, ["$-1\r\n"]);
            else send(_sock, [bulk(string(store[$ _args[1]]))]);
            break;
        case "ERRME":  send(_sock, ["-ERR fake error\r\n"]); break;
        case "ARR":    send(_sock, ["*3\r\n:1\r\n$1\r\na\r\n*2\r\n:-2\r\n$-1\r\n"]); break;
        case "RESP3":  send(_sock, ["*3\r\n,3.5\r\n#t\r\n%2\r\n+a\r\n:1\r\n+b\r\n:2\r\n"]); break;
        case "HANG":   break;                      // never answers: the client's timeout ends it
        case "CLOSE":  network_destroy(_sock); variable_struct_remove(conns, string(_sock)); break;
        case "SUBSCRIBE": case "PSUBSCRIBE": case "UNSUBSCRIBE": case "PUNSUBSCRIBE":
            conns[$ string(_sock)].sub = true;
            for (var _i = 1; _i < array_length(_args); _i++) send(_sock, ["*3\r\n", bulk(string_lower(_c)), bulk(_args[_i]), ":1\r\n"]);
            break;
        default:       send(_sock, ["-ERR unknown command '" + _args[0] + "'\r\n"]); break;
    }
};

// Pushes a pub/sub message to every subscriber connection (payload: a string or an array of bytes)
publish = function(_channel, _payload, _pattern = "")
{
    var _names = variable_struct_get_names(conns), _n = 0;
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _st = conns[$ _names[_i]];
        if (!_st.sub) continue;
        var _pl = is_array(_payload) ? bulk_bytes(_payload) : [bulk(_payload)];
        if (_pattern == "") send(_st.sock, array_concat(["*3\r\n", bulk("message"), bulk(_channel)], _pl));
        else send(_st.sock, array_concat(["*4\r\n", bulk("pmessage"), bulk(_pattern), bulk(_channel)], _pl));
        _n++;
    }
    return _n;
};

close_subscribers = function()
{
    var _names = variable_struct_get_names(conns), _n = 0;
    for (var _i = 0; _i < array_length(_names); _i++)
    {
        var _st = conns[$ _names[_i]];
        if (_st.sub) { network_destroy(_st.sock); variable_struct_remove(conns, _names[_i]); _n++; }
    }
    return _n;
};

// ---- the checks -----------------------------------------------------------------------------------------------------
keep = function(_name) { var _ctx = { owner: id, name: _name }; return method(_ctx, function(_r) { owner.results[$ name] = _r; }); };
got = function(_name) { return !is_undefined(results[$ _name]); };
on_message = function(_m)
{
    var _bytes = [];
    if (_m.payload != 0) { var _b = redis_payload_buffer(_m.payload, _m.size); if (!is_undefined(_b)) repeat (_m.size) array_push(_bytes, buffer_read(_b, buffer_u8)); }
    array_push(msgs, { channel: _m.channel, pattern: _m.pattern, text: _m.text, size: _m.size, bytes: _bytes });
};
on_status = function(_s) { array_push(statuses, _s.connected); };
find_msg = function(_text) { for (var _i = 0; _i < array_length(msgs); _i++) if (msgs[_i].text == _text) return msgs[_i]; return undefined; };

act_start = function()
{
    rd_check("fake Redis server listens on 127.0.0.1", server >= 0, "port " + string(port));
    var _v = redis_version();
    rd_check("redis_version", is_string(_v) && string_pos("hiredis", _v) > 0, string(_v));
    var _c = redis_connect("127.0.0.1", 1);
    var _e = redis_connect_last_error();
    rd_check("connect to a closed port: 0 and a reason", _c == 0 && _e != "", _e);
    client = redis_connect("127.0.0.1", port);
    rd_check("redis_connect to the fake server", client > 0 && redis_is_connected(client), redis_connect_last_error());
};

act_async = function()
{
    results = {};
    t0 = get_timer();
    redis_async_send(client, ["PING"], keep("ping"));
    redis_async_send(client, ["ECHO", "hi ñandú ✓"], keep("echo"));
    redis_async_send(client, ["SET", "k", "v1"], keep("set"));
    redis_async_send(client, ["GET", "k"], keep("get"));
    for (var _i = 1; _i <= 50; _i++) redis_async_send(client, ["INCR", "n"], keep("incr" + string(_i)));
    redis_async_send(client, ["GET", "missing"], keep("none"));
    redis_async_send(client, ["GET", "big"], keep("big"));
    redis_async_send(client, ["ERRME"], keep("err"));
    redis_async_send(client, ["ARR"], keep("arr"));
    redis_async_send(client, ["RESP3"], keep("resp3"));
    redis_async_send(424242, ["PING"], keep("badclient"));
    raw = undefined;
    var _argv = redis_pack_argv(["GET", "bin"]);
    raw_id = redis_async_command(client, _argv, 2, function(_e) { raw = _e; });
    buffer_delete(_argv);
    rd_check("redis_async_command returns a request id", raw_id > 0);
};

wait_async = function(_f)
{
    var _all = got("ping") && got("echo") && got("get") && got("incr50") && got("none") && got("big") && got("err") && got("arr") && got("resp3") && got("badclient") && !is_undefined(raw);
    if (!_all && _f < 1200) return false;
    rd_log($"async replies in {round((get_timer() - t0) / 1000)} ms, {_f} frames");
    rd_check("PING -> PONG", got("ping") && results.ping.ok && results.ping.value == "PONG");
    rd_check("UTF-8 round trip (ECHO)", got("echo") && results.echo.value == "hi ñandú ✓", got("echo") ? string(results.echo.value) : "");
    rd_check("SET then GET", got("get") && results.get.value == "v1");
    var _order = true;
    for (var _i = 1; _i <= 50; _i++) if (!got("incr" + string(_i)) || results[$ "incr" + string(_i)].value != _i) _order = false;
    rd_check("50 INCR replies, in order", _order);
    rd_check("nil -> undefined", got("none") && results.none.ok && is_undefined(results.none.value));
    rd_check("100 KB reply", got("big") && results.big.ok && string_length(results.big.value) == 100000);
    rd_check("error reply -> ok false", got("err") && !results.err.ok && results.err.err == "ERR fake error", got("err") ? results.err.err : "");
    var _a = got("arr") ? results.arr.value : undefined;
    rd_check("nested array with nil", is_array(_a) && array_length(_a) == 3 && _a[0] == 1 && _a[1] == "a" && is_array(_a[2]) && _a[2][0] == -2 && is_undefined(_a[2][1]), string(_a));
    var _r3 = got("resp3") ? results.resp3.value : undefined;
    rd_check("RESP3 double, bool, map (4 elements)", is_array(_r3) && _r3[0] == 3.5 && _r3[1] == true && is_array(_r3[2]) && array_length(_r3[2]) == 4 && _r3[2][0] == "a" && _r3[2][3] == 2, string(_r3));
    rd_check("unknown client -> 'Invalid client'", got("badclient") && !results.badclient.ok && results.badclient.err == "Invalid client");
    if (!rd_check("raw RedisReply", !is_undefined(raw) && raw.ok && raw.request_id == raw_id && raw.size == 10 && raw.payload > 0)) return true;
    var _small = buffer_create(4, buffer_fixed, 1);
    rd_check("payload too big for the buffer: kept", redis_payload_read(raw.payload, _small, 0) < -1);
    buffer_delete(_small);
    var _b = buffer_create(32, buffer_fixed, 1);
    var _n = redis_payload_read(raw.payload, _b, 0);
    buffer_seek(_b, buffer_seek_start, 0);
    var _t = buffer_read(_b, buffer_u8), _len = buffer_read(_b, buffer_u32), _bytes = [];
    repeat (_len) array_push(_bytes, buffer_read(_b, buffer_u8));
    rd_check("binary reply bytes intact", _n == 10 && _t == Redis_TLVType.STRING && array_equals(_bytes, [97, 98, 0, 99, 255]), string(_bytes));
    rd_check("payload read twice: -1", redis_payload_read(raw.payload, _b, 0) == -1);
    buffer_delete(_b);
    return true;
};

act_timeout = function()
{
    results = {};
    rd_check("redis_set_timeout_ms(800)", redis_set_timeout_ms(client, 800));
    t0 = get_timer();
    redis_async_send(client, ["HANG"], keep("hang"));
    redis_async_send(client, ["PING"], keep("after"));
};

wait_timeout = function(_f)
{
    if (!(got("hang") && got("after")) && _f < 900) return false;
    rd_check("no answer: the command times out", got("hang") && !results.hang.ok && results.hang.err != "", got("hang") ? results.hang.err : "no callback");
    rd_check("the next command reconnects", got("after") && results.after.ok && results.after.value == "PONG");
    rd_check("the server saw a second connection", connects >= 2, string(connects));
    results = {};
    redis_async_send(client, ["CLOSE"], keep("close"));
    redis_async_send(client, ["PING"], keep("after2"));
    return true;
};

wait_close = function(_f)
{
    if (!(got("close") && got("after2")) && _f < 900) return false;
    rd_check("server closes the connection: the command fails", got("close") && !results.close.ok, got("close") ? results.close.err : "no callback");
    rd_check("...and the next one reconnects", got("after2") && results.after2.ok);
    redis_set_timeout_ms(client, 5000);
    return true;
};

act_pubsub = function()
{
    msgs = []; statuses = [];
    rd_check("redis_pubsub_start_ex", redis_pubsub_start_ex("127.0.0.1", port, undefined, on_message, on_status), redis_pubsub_last_error());
    redis_pubsub_subscribe("gmext:ph");
    redis_pubsub_psubscribe("gmext:ph:*");
};

wait_subscribed = function(_f)
{
    if (((counts[$ "SUBSCRIBE"] ?? 0) < 1 || (counts[$ "PSUBSCRIBE"] ?? 0) < 1) && _f < 600) return false;
    rd_check("the server got SUBSCRIBE and PSUBSCRIBE", (counts[$ "SUBSCRIBE"] ?? 0) >= 1 && (counts[$ "PSUBSCRIBE"] ?? 0) >= 1);
    publish("gmext:ph", "hello");
    publish("gmext:ph:1", "pattern hi", "gmext:ph:*");
    publish("gmext:ph", [97, 0, 255]);
    return true;
};

wait_messages = function(_f)
{
    if (array_length(msgs) < 3 && _f < 600) return false;
    var _m = find_msg("hello");
    rd_check("channel message", !is_undefined(_m) && _m.channel == "gmext:ph" && _m.pattern == "");
    _m = find_msg("pattern hi");
    rd_check("pattern message: channel and pattern", !is_undefined(_m) && _m.channel == "gmext:ph:1" && _m.pattern == "gmext:ph:*");
    var _bin = undefined;
    for (var _i = 0; _i < array_length(msgs); _i++) if (msgs[_i].size == 3) _bin = msgs[_i];
    rd_check("binary message through its payload handle", !is_undefined(_bin) && _bin.text == "" && array_equals(_bin.bytes, [97, 0, 255]), is_undefined(_bin) ? "none" : string(_bin.bytes));
    rd_check("on_status: connected", array_length(statuses) >= 1 && statuses[0]);
    rd_check("the server closes the subscriber", close_subscribers() == 1);
    return true;
};

wait_resubscribed = function(_f)
{
    if ((counts[$ "SUBSCRIBE"] ?? 0) < 2 && _f < 1200) return false;
    rd_check("reconnected and subscribed again", (counts[$ "SUBSCRIBE"] ?? 0) >= 2 && (counts[$ "PSUBSCRIBE"] ?? 0) >= 2, string(counts));
    publish("gmext:ph", "again");
    return true;
};

wait_again = function(_f)
{
    if (is_undefined(find_msg("again")) && _f < 600) return false;
    rd_check("message after the reconnect", !is_undefined(find_msg("again")));
    rd_check("on_status: up, down, up", array_equals(statuses, [true, false, true]), string(statuses));
    rd_check("redis_pubsub_stop", redis_pubsub_stop() && !redis_pubsub_is_running());
    return true;
};

// The polling API
act_poll_api = function()
{
    redis_async_stop();
    poll_signals = 0;
    rd_check("redis_async_start (polling API)", redis_async_start(function(_r) { poll_signals++; }, function(_c) { poll_signals++; }));
    var _argv = redis_pack_argv(["PING"]);
    rd_check("redis_async_cmd_argv", redis_async_cmd_argv(client, 77, _argv, 1));
    buffer_delete(_argv);
    rd_check("redis_pubsub_start (polling API)", redis_pubsub_start("127.0.0.1", port), redis_pubsub_last_error());
    redis_pubsub_subscribe("gmext:poll");
};

wait_poll_api = function(_f)
{
    if ((redis_async_pending() < 1 || (counts[$ "SUBSCRIBE"] ?? 0) < 3) && _f < 600) return false;
    var _buf = buffer_create(256, buffer_fixed, 1);
    var _n = redis_async_poll(_buf, 256);
    buffer_seek(_buf, buffer_seek_start, 0);
    var _rid = redis_read_u64(_buf), _cid = redis_read_u64(_buf), _ok = buffer_read(_buf, buffer_u8), _len = buffer_read(_buf, buffer_u32);
    var _tlv = redis_tlv_decode(_buf);
    rd_check("redis_async_poll: request 77, PONG", _n > 0 && _rid == 77 && _ok == 1 && _tlv.v == "PONG", $"{_n} {_rid} {_tlv.v}");
    buffer_delete(_buf);
    publish("gmext:poll", "polled");
    return true;
};

wait_poll_api_msg = function(_f)
{
    if (redis_pubsub_pending() < 1 && _f < 600) return false;
    var _buf = buffer_create(64, buffer_fixed, 1);
    var _n = redis_pubsub_poll(_buf, 64);
    buffer_seek(_buf, buffer_seek_start, 0);
    var _ch = buffer_read_text(_buf, buffer_read(_buf, buffer_u32));
    var _pl = buffer_read_text(_buf, buffer_read(_buf, buffer_u32));
    rd_check("redis_pubsub_poll: the message", _n > 0 && _ch == "gmext:poll" && _pl == "polled", $"{_n} {_ch} {_pl}");
    rd_check("the done signal arrived", poll_signals >= 1, string(poll_signals));
    redis_pubsub_stop();
    redis_async_stop();
    rd_check("redis_disconnect", redis_disconnect(client) && !redis_disconnect(client));
    client = 0;
    return true;
};

steps = new RdSteps(id, [act_start, act_async, wait_async, act_timeout, wait_timeout, wait_close, act_pubsub, wait_subscribed, wait_messages, wait_resubscribed, wait_again, act_poll_api, wait_poll_api, wait_poll_api_msg]);
buttons = [["Run all", function() { steps.start(); }]];
if (global.rd_autotest) steps.start();
