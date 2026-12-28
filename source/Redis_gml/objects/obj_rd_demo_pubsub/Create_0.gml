/// Pub/Sub: one background subscriber (redis_pubsub_*), a normal client publishes.
global.rd_page_log = [];
pub = rd_connect();
msgs = [];          // every message received: { channel, pattern, text, size, bytes }
statuses = [];      // every RedisPubSubStatus
burst_n = 300;

// Runs on a later frame for every message. Binary messages (with a 0 byte) are read from their payload handle here
on_message = function(_m)
{
    var _bytes = [];
    if (_m.payload != 0)
    {
        var _b = redis_payload_buffer(_m.payload, _m.size);
        if (!is_undefined(_b)) repeat (_m.size) array_push(_bytes, buffer_read(_b, buffer_u8));
    }
    array_push(msgs, { channel: _m.channel, pattern: _m.pattern, text: _m.text, size: _m.size, bytes: _bytes, binary: _m.payload != 0 });
};
on_status = function(_s) { array_push(statuses, { connected: _s.connected, error: _s.error }); };

find_msg = function(_ch, _text)
{
    for (var _i = 0; _i < array_length(msgs); _i++) if (msgs[_i].channel == _ch && msgs[_i].text == _text) return msgs[_i];
    return undefined;
};
has_msg = function(_ch, _text) { return !is_undefined(find_msg(_ch, _text)); };

publish = function(_ch, _payload)
{
    var _r = redis_command(pub, ["PUBLISH", _ch, _payload]);
    return _r.ok ? _r.value : -1;
};

act_start = function()
{
    msgs = [];
    statuses = [];
    var _ok = redis_pubsub_start_ex(global.rd_host, global.rd_port, rd_options(), on_message, on_status);
    rd_check("redis_pubsub_start_ex", _ok, redis_pubsub_last_error());
    rd_check("second start is refused", !redis_pubsub_start_ex(global.rd_host, global.rd_port, rd_options(), on_message, on_status) && !redis_pubsub_start(global.rd_host, global.rd_port));
    rd_check("redis_pubsub_is_running", redis_pubsub_is_running());
    rd_check("redis_pubsub_is_connected", redis_pubsub_is_connected());
    rd_check("subscribe", redis_pubsub_subscribe("gmext:chat"));
    rd_check("psubscribe gmext:room:*", redis_pubsub_psubscribe("gmext:room:*"));
};

act_publish = function()
{
    var _n = publish("gmext:chat", "hello from GameMaker");
    rd_check("PUBLISH gmext:chat reaches 1+ subscriber", _n >= 1, string(_n));
    _n = publish("gmext:room:7", "pattern hello");
    rd_check("PUBLISH gmext:room:7 reaches the pattern", _n >= 1, string(_n));
    publish("gmext:room:1", "ñandú ✓ 日本");
    // A binary message: 5 bytes with a 0 in the middle
    var _bin = buffer_create(5, buffer_fixed, 1);
    buffer_write(_bin, buffer_u8, 97); buffer_write(_bin, buffer_u8, 98); buffer_write(_bin, buffer_u8, 0);
    buffer_write(_bin, buffer_u8, 99); buffer_write(_bin, buffer_u8, 255);
    redis_command(pub, ["PUBLISH", "gmext:chat", { buffer: _bin, size: 5 }]);
    buffer_delete(_bin);
};

find_binary = function()
{
    for (var _i = 0; _i < array_length(msgs); _i++) if (msgs[_i].binary) return msgs[_i];
    return undefined;
};

wait_messages = function(_f)
{
    if (!(has_msg("gmext:chat", "hello from GameMaker") && has_msg("gmext:room:7", "pattern hello") && has_msg("gmext:room:1", "ñandú ✓ 日本") && !is_undefined(find_binary())) && _f < 1800) return false;
    var _m = find_msg("gmext:chat", "hello from GameMaker");
    rd_check("channel message received", !is_undefined(_m) && _m.pattern == "" && _m.size == 20 && !_m.binary);
    _m = find_msg("gmext:room:7", "pattern hello");
    rd_check("pattern message: real channel and the pattern", !is_undefined(_m) && _m.pattern == "gmext:room:*", is_undefined(_m) ? "" : _m.pattern);
    rd_check("UTF-8 payload", has_msg("gmext:room:1", "ñandú ✓ 日本"));
    _m = find_binary();
    rd_check("binary message: payload handle, bytes intact", !is_undefined(_m) && _m.text == "" && _m.size == 5 && array_equals(_m.bytes, [97, 98, 0, 99, 255]), is_undefined(_m) ? "none" : string(_m.bytes));
    rd_check("on_status: connected once", array_length(statuses) == 1 && statuses[0].connected, string(statuses));
    rd_log($"received in {_f} frames");
    return true;
};

act_unsubscribe = function()
{
    rd_check("unsubscribe gmext:chat", redis_pubsub_unsubscribe("gmext:chat"));
    rd_check("punsubscribe gmext:room:*", redis_pubsub_punsubscribe("gmext:room:*"));
};

wait_unsubscribed = function(_f)
{
    if (rd_numsub(pub, "gmext:chat") != 0 && _f < 1800) return false;  // until the server has the UNSUBSCRIBE
    var _n = publish("gmext:chat", "nobody listens");
    rd_check("after unsubscribe nobody receives", _n == 0, string(_n));
    publish("gmext:room:7", "nobody either");
    redis_pubsub_subscribe("gmext:burst");
    return true;
};

act_burst = function(_f)
{
    if (rd_numsub(pub, "gmext:burst") < 1 && _f < 1800) return false;  // the burst subscription goes out first
    for (var _i = 0; _i < burst_n; _i++) publish("gmext:burst", string(_i));
    return true;
};

wait_burst = function(_f)
{
    var _got = [];
    for (var _i = 0; _i < array_length(msgs); _i++) if (msgs[_i].channel == "gmext:burst") array_push(_got, real(msgs[_i].text));
    if (array_length(_got) < burst_n && _f < 3000) return false;
    var _in_order = true;
    for (var _i = 0; _i < array_length(_got); _i++) if (_got[_i] != _i) { _in_order = false; break; }
    rd_check($"burst of {burst_n} messages, all received", array_length(_got) == burst_n, string(array_length(_got)));
    rd_check("in order", _in_order);
    rd_check("unsubscribed channels stayed quiet", !has_msg("gmext:chat", "nobody listens") && !has_msg("gmext:room:7", "nobody either"));
    return true;
};

act_stop = function()
{
    rd_check("redis_pubsub_stop", redis_pubsub_stop());
    rd_check("not running", !redis_pubsub_is_running() && !redis_pubsub_is_connected());
    rd_check("subscribe after stop is refused", !redis_pubsub_subscribe("gmext:chat"));
    rd_check("stop twice is harmless", redis_pubsub_stop());
    rd_check("a deliberate stop sends no on_status", array_length(statuses) == 1, string(array_length(statuses)));
};

// The polling API: redis_pubsub_start + redis_pubsub_poll (no AUTH: needs a server
// without a password)
act_poll_api = function()
{
    if (global.rd_password != "") { rd_log("polling API (redis_pubsub_start, no AUTH): skipped, the server has a password"); return; }
    rd_check("redis_pubsub_start (polling API)", redis_pubsub_start(global.rd_host, global.rd_port), redis_pubsub_last_error());
    redis_pubsub_subscribe("gmext:poll");
};

wait_poll_api = function(_f)
{
    if (global.rd_password != "") return true;
    if (rd_numsub(pub, "gmext:poll") < 1 && _f < 1800) return false;
    publish("gmext:poll", "polled");
    var _t = get_timer();
    while (redis_pubsub_pending() < 1 && get_timer() - _t < 3000000) {}
    var _buf = buffer_create(64, buffer_fixed, 1);
    var _n = redis_pubsub_poll(_buf, 64);
    buffer_seek(_buf, buffer_seek_start, 0);
    var _ch = buffer_read_text(_buf, buffer_read(_buf, buffer_u32));
    var _pl = buffer_read_text(_buf, buffer_read(_buf, buffer_u32));
    rd_check("redis_pubsub_poll: the message", _n > 0 && _ch == "gmext:poll" && _pl == "polled", $"{_n} {_ch} {_pl}");
    rd_check("no callback mode: msgs untouched", is_undefined(find_msg("gmext:poll", "polled")));
    buffer_delete(_buf);
    redis_pubsub_stop();
    return true;
};

steps = new RdSteps(id, [act_start, function(_f) { return rd_numsub(pub, "gmext:chat") >= 1 || _f > 1800; }, act_publish, wait_messages, act_unsubscribe, wait_unsubscribed, act_burst, wait_burst, act_stop, act_poll_api, wait_poll_api]);
buttons = [
    ["Run all",                 function() { steps.start(); }],
    ["Start + subscribe",       act_start],
    ["Publish 3 messages",      act_publish],
    ["Unsubscribe",             act_unsubscribe],
    ["Publish a burst",         function() { redis_pubsub_subscribe("gmext:burst"); for (var _i = 0; _i < burst_n; _i++) publish("gmext:burst", string(_i)); }],
    ["Stop",                    act_stop],
];
if (global.rd_autotest) steps.start();
