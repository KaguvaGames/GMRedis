/// Async callbacks: commands run on the extension's worker thread; each request's callback runs on a later frame.
global.rd_page_log = [];
client = rd_connect();
results = [];       // results of the current scenario, in callback order
sent = 0;
t0 = 0;
batch = 200;
redis_command(client, ["DEL", "gmext:counter", "gmext:list"]);

on_result = function(_r) { array_push(results, _r); };

act_begin = function()
{
    // No start call: the worker starts with the first command
    results = [];
    sent = redis_async_send(client, ["PING"], on_result) > 0;
    rd_check("the first command starts the worker", sent && redis_async_is_running());
    var _argv = redis_pack_argv(["PING"]);
    rd_check("redis_async_command refuses client 0", redis_async_command(0, _argv, 1, on_result) == 0);
    rd_check("redis_async_command refuses argc 0", redis_async_command(client, _argv, 0, on_result) == 0);
    buffer_delete(_argv);
};

wait_begin = function(_f)
{
    if (array_length(results) < 1 && _f < 1800) return false;
    rd_check("PING -> PONG through the callback", array_length(results) == 1 && results[0].ok && results[0].value == "PONG", array_length(results) ? rd_show_result(results[0]) : "no callback");
    return true;
};

act_batch = function()
{
    results = [];
    t0 = get_timer();
    sent = 0;
    for (var _i = 0; _i < batch; _i++) if (redis_async_send(client, ["INCR", "gmext:counter"], on_result) > 0) sent++;
    rd_check($"{batch} INCR queued", sent == batch, string(sent));
};

wait_batch = function(_f)
{
    if (array_length(results) < sent && _f < 3000) return false;
    var _ms = (get_timer() - t0) / 1000;
    var _ok = true, _order = true, _ids = {}, _why = "";
    for (var _i = 0; _i < array_length(results); _i++)
    {
        var _r = results[_i];
        if (!_r.ok && _ok) { _ok = false; _why = $"request {_i + 1}: {_r.err}"; }
        if (_r.value != _i + 1) _order = false;
        _ids[$ string(_r.request_id)] = true;
    }
    rd_check($"{batch} callbacks, one each", array_length(results) == batch && variable_struct_names_count(_ids) == batch, string(array_length(results)));
    rd_check("all ok", _ok, _why);
    rd_check("in order (values 1..200)", _order);
    rd_check("callback replies never wait for redis_async_poll", redis_async_pending() == 0, string(redis_async_pending()));
    rd_log($"{batch} requests in {round(_ms)} ms, {_f} frames");
    return true;
};

act_errors = function()
{
    results = [];
    redis_command(client, ["RPUSH", "gmext:list", "a"]);
    var _a = redis_async_send(424242, ["PING"], on_result);
    var _b = redis_async_send(client, ["GET", "gmext:list"], on_result);
    var _c = redis_async_send(client, ["PING"], on_result);
    rd_check("unknown client: still queued (the error comes as a result)", _a > 0);
    sent = (_a > 0) + (_b > 0) + (_c > 0);
};

wait_errors = function(_f)
{
    if (array_length(results) < sent && _f < 1800) return false;
    rd_check("3 callbacks", array_length(results) == 3, string(array_length(results)));
    if (array_length(results) < 3) return true;
    rd_check("unknown client -> ok false 'Invalid client'", !results[0].ok && results[0].err == "Invalid client", results[0].err);
    rd_check("error reply -> ok false WRONGTYPE", !results[1].ok && string_pos("WRONGTYPE", results[1].err) == 1, results[1].err);
    rd_check("the next request works", results[2].ok && results[2].value == "PONG", rd_show_result(results[2]));
    return true;
};

act_stop_with_queue = function()
{
    // A 1 s BLPOP keeps the worker busy; the 5 PINGs behind it never run: stopping completes them with an error
    results = [];
    redis_async_send(client, ["BLPOP", "gmext:nothing", 1], on_result);
    for (var _i = 0; _i < 5; _i++) redis_async_send(client, ["PING"], on_result);
    rd_check("redis_async_stop", redis_async_stop());
    rd_check("not running", !redis_async_is_running());
};

wait_stop = function(_f)
{
    if (array_length(results) < 6 && _f < 600) return false;
    var _stopped = 0;
    for (var _i = 0; _i < array_length(results); _i++) if (!results[_i].ok && results[_i].err == "async stopped") _stopped++;
    rd_check("stop: all 6 callbacks ran once", array_length(results) == 6, string(array_length(results)));
    rd_check("stop: queued ones end with 'async stopped'", _stopped >= 5, string(_stopped));
    results = [];
    rd_check("the next command starts the worker again", redis_async_send(client, ["PING"], on_result) > 0 && redis_async_is_running());
    return true;
};

wait_restart = function(_f)
{
    if (array_length(results) < 1 && _f < 1800) return false;
    rd_check("works after a restart", array_length(results) == 1 && results[0].ok, array_length(results) ? rd_show_result(results[0]) : "no callback");
    return true;
};

// The raw callback event and payload handles (what redis_async_send does for you)
act_payload = function()
{
    raw = undefined;
    redis_command(client, ["SET", "gmext:counter", "12345"]);
    var _argv = redis_pack_argv(["GET", "gmext:counter"]);
    raw_id = redis_async_command(client, _argv, 2, function(_e) { raw = _e; });
    buffer_delete(_argv);
    rd_check("redis_async_command returns an id", raw_id > 0);
};

wait_payload = function(_f)
{
    if (is_undefined(raw) && _f < 1800) return false;
    if (!rd_check("RedisReply arrived", !is_undefined(raw))) return true;
    rd_check("request_id / client / ok", raw.request_id == raw_id && raw.client == client && raw.ok && raw.error == "", $"{raw.request_id} {raw.client} {raw.ok} {raw.error}");
    rd_check("size = TLV of a 5-byte string", raw.size == 10 && raw.payload > 0, $"size {raw.size} payload {raw.payload}");
    var _small = buffer_create(4, buffer_fixed, 1);
    var _n = redis_payload_read(raw.payload, _small, 0);
    rd_check("too small: below -1, payload kept", _n < -1 && -_n >= 10, string(_n));
    var _buf = buffer_create(64, buffer_fixed, 1);
    _n = redis_payload_read(raw.payload, _buf, 2);
    buffer_seek(_buf, buffer_seek_start, 2);
    var _tlv = redis_tlv_decode(_buf);
    rd_check("read at offset 2: the reply", _n == 10 && _tlv.t == Redis_TLVType.STRING && _tlv.v == "12345", $"{_n} {_tlv.t} {_tlv.v}");
    rd_check("read twice: -1 (freed)", redis_payload_read(raw.payload, _buf, 0) == -1);
    rd_check("free an unknown handle: false", !redis_payload_free(raw.payload));
    buffer_delete(_small);
    buffer_delete(_buf);
    return true;
};

// The polling API: start + cmd_argv + poll
act_poll_api = function()
{
    redis_async_stop();
    poll_signals = 0;
    rd_check("redis_async_start (polling API)", redis_async_start(function(_rid) { poll_signals++; }, function(_cid) { poll_signals++; }));
    rd_check("a second start is refused (callbacks kept)", !redis_async_start(function() {}, function() {}));
    var _argv = redis_pack_argv(["PING"]);
    rd_check("redis_async_cmd_argv refuses request id 0", !redis_async_cmd_argv(client, 0, _argv, 1));
    rd_check("redis_async_cmd_argv", redis_async_cmd_argv(client, 77, _argv, 1));
    buffer_delete(_argv);
};

wait_poll_api = function(_f)
{
    if ((redis_async_pending() < 1 || poll_signals < 1) && _f < 1800) return false;
    var _buf = buffer_create(256, buffer_fixed, 1);
    var _n = redis_async_poll(_buf, 256);
    buffer_seek(_buf, buffer_seek_start, 0);
    var _rid = redis_read_u64(_buf), _cid = redis_read_u64(_buf), _ok = buffer_read(_buf, buffer_u8), _len = buffer_read(_buf, buffer_u32);
    var _tlv = redis_tlv_decode(_buf);
    rd_check("poll: request 77, ok, PONG", _n > 0 && _rid == 77 && _cid == client && _ok == 1 && _tlv.v == "PONG", $"{_n} {_rid} {_ok} {_tlv.v}");
    rd_check("the done signal arrived", poll_signals == 1, string(poll_signals));
    rd_check("queue empty", redis_async_poll(_buf, 256) == 0 && redis_async_pending() == 0);
    buffer_delete(_buf);
    redis_async_stop();
    return true;
};

raw = undefined;
raw_id = 0;
poll_signals = 0;
steps = new RdSteps(id, [act_begin, wait_begin, act_batch, wait_batch, act_errors, wait_errors, act_stop_with_queue, wait_stop, wait_restart, act_payload, wait_payload, act_poll_api, wait_poll_api]);
buttons = [
    ["Run all",                   function() { steps.start(); }],
    ["PING",                      act_begin],
    ["Send " + string(batch) + " INCR", act_batch],
    ["Error results",             act_errors],
    ["Stop with requests queued", act_stop_with_queue],
    ["Polling API",            act_poll_api],
];
if (global.rd_autotest) steps.start();
