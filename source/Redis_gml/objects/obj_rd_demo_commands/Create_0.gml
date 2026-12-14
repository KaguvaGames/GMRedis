/// Commands: sync commands (redis_command / redis_call) and how each reply type arrives in GML.
global.rd_page_log = [];
client = rd_connect();
keys = ["gmext:str", "gmext:n", "gmext:h", "gmext:l", "gmext:t", "gmext:big", "gmext:bin", "gmext:z"];
if (client == 0) rd_log("connect failed: " + redis_connect_last_error(), RD_COL_BAD);

act_strings = function()
{
    var _text = "héllo ✓ GameMaker";
    var _s = redis_command(client, ["SET", "gmext:str", _text]);
    rd_check("SET -> status OK", _s.ok && _s.type == Redis_TLVType.STATUS && _s.value == "OK", rd_show_result(_s));
    var _g = redis_command(client, ["GET", "gmext:str"]);
    rd_check("GET -> the same UTF-8 string", _g.ok && _g.type == Redis_TLVType.STRING && _g.value == _text, rd_show_result(_g));
    var _l = redis_command(client, ["STRLEN", "gmext:str"]);
    rd_check("STRLEN counts bytes", _l.ok && _l.value == string_byte_length(_text), rd_show_result(_l));
};

act_numbers = function()
{
    redis_command(client, ["SET", "gmext:n", 10]);
    var _i = redis_command(client, ["INCR", "gmext:n"]);
    rd_check("INCR -> integer 11", _i.ok && _i.type == Redis_TLVType.INT64 && _i.value == 11, rd_show_result(_i));
    _i = redis_command(client, ["INCRBY", "gmext:n", -25]);
    rd_check("INCRBY -25 -> negative -14", _i.ok && _i.value == -14, rd_show_result(_i));
    _i = redis_command(client, ["INCRBY", "gmext:n", "4000000000000"]);
    rd_check("64-bit integers", _i.ok && _i.value == 3999999999986, rd_show_result(_i));
    var _f = redis_command(client, ["INCRBYFLOAT", "gmext:n", 0.5]);
    rd_check("INCRBYFLOAT -> bulk string (RESP2)", _f.ok && _f.value == "3999999999986.5", rd_show_result(_f));
};

act_hash_list = function()
{
    redis_command(client, ["DEL", "gmext:h", "gmext:l"]);
    var _h = redis_command(client, ["HSET", "gmext:h", "name", "Ada", "score", 42]);
    rd_check("HSET 2 fields -> 2", _h.ok && _h.value == 2, rd_show_result(_h));
    var _all = redis_command(client, ["HGETALL", "gmext:h"]);
    rd_check("HGETALL -> array of 4 (field, value...)", _all.ok && is_array(_all.value) && array_length(_all.value) == 4, rd_show_result(_all));
    var _p = redis_command(client, ["RPUSH", "gmext:l", "x", "y", "z"]);
    rd_check("RPUSH -> 3", _p.ok && _p.value == 3, rd_show_result(_p));
    var _r = redis_command(client, ["LRANGE", "gmext:l", 0, -1]);
    rd_check("LRANGE -> [x, y, z]", _r.ok && array_equals(_r.value, ["x", "y", "z"]), rd_show_result(_r));
    var _e = redis_command(client, ["LRANGE", "gmext:none", 0, -1]);
    rd_check("empty array", _e.ok && is_array(_e.value) && array_length(_e.value) == 0, rd_show_result(_e));
};

act_nil_ttl = function()
{
    var _g = redis_command(client, ["GET", "gmext:missing"]);
    rd_check("GET missing key -> nil (undefined)", _g.ok && _g.type == Redis_TLVType.NIL && is_undefined(_g.value), rd_show_result(_g));
    redis_command(client, ["SET", "gmext:str", "v"]);
    var _m = redis_command(client, ["MGET", "gmext:str", "gmext:missing"]);
    rd_check("MGET -> [\"v\", nil]", _m.ok && array_length(_m.value) == 2 && _m.value[0] == "v" && is_undefined(_m.value[1]), rd_show_result(_m));
    redis_command(client, ["SET", "gmext:t", "soon gone", "EX", 60]);
    var _t = redis_command(client, ["TTL", "gmext:t"]);
    rd_check("SET EX 60 -> TTL 1..60", _t.ok && _t.value > 0 && _t.value <= 60, rd_show_result(_t));
};

act_big_binary = function()
{
    var _big = string_repeat("abcdefghij", 20000);
    var _s = redis_command(client, ["SET", "gmext:big", _big]);
    rd_check("SET 200 KB", _s.ok, rd_show_result(_s));
    var _g = redis_command(client, ["GET", "gmext:big"]);
    rd_check("GET 200 KB without retry: 'reply too big'", !_g.ok && string_pos("too big", _g.err) > 0, _g.err);
    rd_check("redis_cmd_pack_len_last has its size", redis_cmd_pack_len_last() == 200005, string(redis_cmd_pack_len_last()));
    _g = redis_command(client, ["GET", "gmext:big"], true);
    rd_check("GET 200 KB with _retry_if_big", _g.ok && string_length(_g.value) == 200000, _g.ok ? string(string_length(_g.value)) + " chars" : _g.err);

    var _bin = "line 1\nline 2\ttab  \"quoted\" \\ end";
    redis_command(client, ["SET", "gmext:bin", _bin]);
    _g = redis_command(client, ["GET", "gmext:bin"]);
    rd_check("newlines, tabs, quotes survive", _g.ok && _g.value == _bin, rd_show_result(_g));

    // Binary-safe arguments: a buffer reference with a 0 byte in the middle
    var _b = buffer_create(5, buffer_fixed, 1);
    buffer_write(_b, buffer_u8, 65); buffer_write(_b, buffer_u8, 0); buffer_write(_b, buffer_u8, 66);
    buffer_write(_b, buffer_u8, 255); buffer_write(_b, buffer_u8, 67);
    redis_command(client, ["SET", "gmext:bin", { buffer: _b, size: 5 }]);
    buffer_delete(_b);
    var _l = redis_command(client, ["STRLEN", "gmext:bin"]);
    rd_check("binary value with a 0 byte keeps 5 bytes", _l.ok && _l.value == 5, rd_show_result(_l));
};

act_compat = function()
{
    // The GameNetworkingSockets helpers: redis_call(client, buffer, argv) -> { ok, reply: { t, v } }
    var _buf = buffer_create(4096, buffer_fixed, 1);
    var _r = redis_call(client, _buf, ["PING"]);
    rd_check("redis_call PING -> STATUS PONG", _r.ok && _r.reply.t == Redis_TLVType.STATUS && _r.reply.v == "PONG", json_stringify(_r));
    _r = redis_call(client, _buf, ["NOSUCHCOMMAND"]);
    rd_check("redis_call error reply -> ok false", !_r.ok && string_pos("unknown command", _r.err) > 0, json_stringify(_r));
    buffer_delete(_buf);
};

act_resp3 = function()
{
    // RESP3 (HELLO 3) adds doubles, booleans and maps. Maps arrive as [k, v, k, v...]
    var _c = rd_connect();
    var _h = redis_command(_c, ["HELLO", 3]);
    if (!rd_check("HELLO 3 (Redis 6+)", _h.ok, _h.ok ? "" : _h.err)) { redis_disconnect(_c); return; }
    redis_command(_c, ["ZADD", "gmext:z", 1.5, "m"]);
    var _z = redis_command(_c, ["ZSCORE", "gmext:z", "m"]);
    rd_check("ZSCORE -> DOUBLE 1.5", _z.ok && _z.type == Redis_TLVType.DOUBLE && _z.value == 1.5, $"type {_z.type}: {rd_show_result(_z)}");
    redis_command(_c, ["HSET", "gmext:h", "name", "Ada", "score", 42]);
    var _m = redis_command(_c, ["HGETALL", "gmext:h"]);
    rd_check("HGETALL map -> [k, v, k, v]", _m.ok && is_array(_m.value) && array_length(_m.value) == 4, rd_show_result(_m));
    var _e = redis_command(_c, ["EXISTS", "gmext:h"]);
    rd_check("integers stay integers", _e.ok && _e.type == Redis_TLVType.INT64 && _e.value == 1, rd_show_result(_e));
    redis_disconnect(_c);
};

act_cleanup = function()
{
    var _args = ["DEL"];
    for (var _i = 0; _i < array_length(keys); _i++) array_push(_args, keys[_i]);
    var _d = redis_command(client, _args);
    rd_check("cleanup DEL", _d.ok, rd_show_result(_d));
};

steps = new RdSteps(id, [act_strings, act_numbers, act_hash_list, act_nil_ttl, act_big_binary, act_compat, act_resp3, act_cleanup]);
buttons = [
    ["Run all",                function() { steps.start(); }],
    ["Strings (UTF-8)",        act_strings],
    ["Numbers",                act_numbers],
    ["Hashes & lists",         act_hash_list],
    ["Nil, MGET, TTL",         act_nil_ttl],
    ["200 KB & binary",        act_big_binary],
    ["redis_call (GNS)",       act_compat],
    ["RESP3",                  act_resp3],
    ["Delete the demo keys",   act_cleanup],
];
if (global.rd_autotest) steps.start();
