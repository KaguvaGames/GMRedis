/// Errors & reconnects: error replies, buffers too small, timeouts and killed connections. Clients reconnect by
/// themselves on their next command (with AUTH, SELECT and the client name again); the subscriber reconnects and
/// subscribes again on its own thread.
global.rd_page_log = [];
admin = rd_connect();
victim = rd_connect({ db: 3, client_name: "gmext-victim" });
slow = 0;
msgs = [];
results = [];
statuses = [];
on_result = function(_r) { array_push(results, _r); };
on_message = function(_m) { array_push(msgs, { channel: _m.channel, text: redis_message_text(_m) }); };
on_status = function(_s) { array_push(statuses, { connected: _s.connected, error: _s.error }); };

kill_victim = function()
{
    var _id = redis_command(victim, ["CLIENT", "ID"]);
    var _k = redis_command(admin, ["CLIENT", "KILL", "ID", _id.value]);
    return _k.ok && _k.value == 1;
};

act_error_replies = function()
{
    redis_command(admin, ["DEL", "gmext:list"]);
    redis_command(admin, ["RPUSH", "gmext:list", "a"]);
    var _r = redis_command(admin, ["GET", "gmext:list"]);
    rd_check("WRONGTYPE error reply", !_r.ok && string_pos("WRONGTYPE", _r.err) == 1, _r.err);
    _r = redis_command(admin, ["NOSUCHCOMMAND", "x"]);
    rd_check("unknown command error reply", !_r.ok && string_pos("unknown command", _r.err) > 0, _r.err);
    _r = redis_command(admin, ["SET", "gmext:x"]);
    rd_check("wrong number of arguments", !_r.ok && string_pos("wrong number", _r.err) > 0, _r.err);
    rd_check("error replies don't break the connection", redis_is_connected(admin) && redis_command(admin, ["PING"]).ok);
};

act_buffers = function()
{
    redis_command(admin, ["SET", "gmext:x", string_repeat("x", 100)]);
    var _argv = redis_pack_argv(["GET", "gmext:x"]);
    var _small = buffer_create(8, buffer_fixed, 1);
    var _n = redis_cmd_argv_pack(admin, _argv, 2, _small, 8);
    rd_check("8-byte buffer: returns -(needed)", _n == -105 && redis_cmd_pack_len_last() == 105, string(_n));
    _n = redis_cmd_argv_pack(admin, _argv, 2, _small, 1000);
    rd_check("outCap larger than the buffer is clamped", _n == -105, string(_n));
    // The native side sees the buffer's size, not what was written: give it an exact-size buffer
    var _exact = buffer_create(18, buffer_fixed, 1);  // [3]GET [7]gmext:x
    buffer_write(_exact, buffer_u32, 3); buffer_write(_exact, buffer_text, "GET");
    buffer_write(_exact, buffer_u32, 7); buffer_write(_exact, buffer_text, "gmext:x");
    _n = redis_cmd_argv_pack(admin, _exact, 3, _small, 8);
    rd_check("argc larger than the pack: -1", _n == -1 && string_pos("argvPack", redis_last_error(admin)) > 0, string(_n) + " " + redis_last_error(admin));
    var _ping = redis_command(admin, ["PING"]);  // (GML evaluates arguments right to left: run it first)
    rd_check("the client still works and its error is cleared", _ping.ok && redis_last_error(admin) == "", redis_last_error(admin));
    buffer_delete(_exact);
    rd_check("argc 0: 0", redis_cmd_argv_pack(admin, _argv, 0, _small, 8) == 0);
    buffer_delete(_small);
    buffer_delete(_argv);
};

act_timeout = function()
{
    // The timeout is set after connecting, so a slow network doesn't make the AUTH itself time out
    slow = rd_connect();
    if (!rd_check("connect", slow > 0, redis_connect_last_error())) return;
    rd_check("redis_set_timeout_ms(1000)", redis_set_timeout_ms(slow, 1000));
    var _t = get_timer();
    var _r = redis_command(slow, ["BLPOP", "gmext:empty", 5]);
    var _ms = (get_timer() - _t) / 1000;
    rd_check("1 s timeout stops a 5 s BLPOP", !_r.ok && _ms >= 900 && _ms < 3500, $"{round(_ms)} ms: {_r.err}");
    rd_check("is_connected false after the timeout", !redis_is_connected(slow));
    rd_check("redis_last_error says why", redis_last_error(slow) != "", redis_last_error(slow));
    _r = redis_command(slow, ["PING"]);
    rd_check("the next command reconnects", _r.ok && _r.value == "PONG", rd_show_result(_r));
    rd_check("is_connected true again", redis_is_connected(slow));
    rd_check("redis_set_timeout_ms rejects 0", redis_set_timeout_ms(slow, 5000) && !redis_set_timeout_ms(slow, 0));
};

act_kill = function()
{
    redis_command(victim, ["SET", "gmext:db3", "kept"]);
    rd_check("CLIENT KILL the victim", kill_victim());
    var _r = redis_command(victim, ["PING"]);
    rd_check("first command after the kill fails (never retried)", !_r.ok, _r.err);
    rd_check("is_connected false", !redis_is_connected(victim));
    _r = redis_command(victim, ["PING"]);
    rd_check("next command reconnects", _r.ok && _r.value == "PONG", rd_show_result(_r));
    _r = redis_command(victim, ["CLIENT", "GETNAME"]);
    rd_check("client name set again", _r.ok && _r.value == "gmext-victim", rd_show_result(_r));
    _r = redis_command(victim, ["GET", "gmext:db3"]);
    rd_check("still in db 3 (SELECT again)", _r.ok && _r.value == "kept", rd_show_result(_r));
};

act_kill_async = function()
{
    results = [];
    kill_victim();
    redis_async_send(victim, ["PING"], on_result);
    redis_async_send(victim, ["PING"], on_result);
};

wait_kill_async = function(_f)
{
    if (array_length(results) < 2 && _f < 1800) return false;
    rd_check("async: 2 callbacks", array_length(results) == 2);
    if (array_length(results) == 2)
    {
        rd_check("async: first fails after the kill", !results[0].ok, results[0].err);
        rd_check("async: second reconnects", results[1].ok && results[1].value == "PONG", rd_show_result(results[1]));
    }
    redis_async_stop();
    return true;
};

act_kill_pubsub = function()
{
    msgs = [];
    statuses = [];
    rd_check("subscriber started", redis_pubsub_start_ex(global.rd_host, global.rd_port, rd_options(), on_message, on_status), redis_pubsub_last_error());
    redis_pubsub_subscribe("gmext:events");
    redis_pubsub_psubscribe("gmext:ev:*");
};

kill_pubsub = function(_f)
{
    if (rd_numsub(admin, "gmext:events") < 1 && _f < 1800) return false;
    var _k = redis_command(admin, ["CLIENT", "KILL", "TYPE", "pubsub"]);
    rd_check("CLIENT KILL TYPE pubsub", _k.ok && _k.value >= 1, rd_show_result(_k));
    return true;
};

wait_pubsub_back = function(_f)
{
    // The thread sees the closed socket, reconnects at once and subscribes again; publish until a message arrives
    if (_f mod 10 == 0)
    {
        redis_command(admin, ["PUBLISH", "gmext:events", "after reconnect"]);
        redis_command(admin, ["PUBLISH", "gmext:ev:1", "pattern after reconnect"]);
    }
    var _ch = false, _pat = false;
    for (var _i = 0; _i < array_length(msgs); _i++)
    {
        if (msgs[_i].text == "after reconnect") _ch = true;
        if (msgs[_i].text == "pattern after reconnect") _pat = true;
    }
    if (!(_ch && _pat) && _f < 1800) return false;
    rd_check("subscriber reconnected: channel message", _ch, $"{_f} frames");
    rd_check("subscriber reconnected: pattern message", _pat);
    rd_check("redis_pubsub_last_error recorded the drop", redis_pubsub_last_error() != "", redis_pubsub_last_error());
    rd_check("redis_pubsub_is_connected", redis_pubsub_is_connected());
    var _seq = "";
    for (var _i = 0; _i < array_length(statuses); _i++) _seq += statuses[_i].connected ? "up " : "down ";
    rd_check("on_status: up, down (with the reason), up", _seq == "up down up " && statuses[1].error != "", _seq + (array_length(statuses) > 1 ? statuses[1].error : ""));
    redis_pubsub_stop();
    return true;
};

act_pubsub_refused = function()
{
    var _ok = redis_pubsub_start_ex("127.0.0.1", 1, rd_options({ connect_timeout_ms: 500 }), on_message, on_status);
    rd_check("subscriber to a closed port: false", !_ok && !redis_pubsub_is_running(), redis_pubsub_last_error());
};

steps = new RdSteps(id, [act_error_replies, act_buffers, act_timeout, act_kill, act_kill_async, wait_kill_async, act_kill_pubsub, kill_pubsub, wait_pubsub_back, act_pubsub_refused]);
buttons = [
    ["Run all",                 function() { steps.start(); }],
    ["Error replies",           act_error_replies],
    ["Small buffers",           act_buffers],
    ["Command timeout",         act_timeout],
    ["Kill the connection",     act_kill],
    ["Kill during async",       function() { act_kill_async(); }],
    ["Subscriber to closed port", act_pubsub_refused],
];
if (global.rd_autotest) steps.start();
