/// Connect & auth: redis_connect + AUTH (the GameNetworkingSockets way), redis_connect_ex with RedisOptions
/// (password, ACL user, database, client name), and logins that must fail.
global.rd_page_log = [];
clients = [];

act_version = function()
{
    var _v = redis_version();
    rd_check("redis_version names hiredis", string_pos("hiredis", _v) > 0, _v);
};

act_plain = function()
{
    var _c = redis_connect(global.rd_host, global.rd_port);
    if (!rd_check("redis_connect(host, port)", _c > 0, _c > 0 ? "client " + string(_c) : redis_connect_last_error())) return;
    array_push(clients, _c);
    if (global.rd_password != "")
    {
        var _a = redis_command(_c, ["AUTH", global.rd_password]);
        rd_check("AUTH <password> as a command", _a.ok && _a.value == "OK", rd_show_result(_a));
    }
    var _p = redis_command(_c, ["PING"]);
    rd_check("PING", _p.ok && _p.value == "PONG", rd_show_result(_p));
    rd_check("redis_is_connected", redis_is_connected(_c));
    rd_check("redis_last_error is empty", redis_last_error(_c) == "", redis_last_error(_c));
};

act_options = function()
{
    var _c = rd_connect({ db: 2, client_name: "gmext-demo", command_timeout_ms: 3000 });
    if (!rd_check("redis_connect_ex(password, db 2, client_name)", _c > 0, _c > 0 ? "client " + string(_c) : redis_connect_last_error())) return;
    array_push(clients, _c);
    var _n = redis_command(_c, ["CLIENT", "GETNAME"]);
    rd_check("CLIENT GETNAME", _n.ok && _n.value == "gmext-demo", rd_show_result(_n));
    redis_command(_c, ["SET", "gmext:db2:probe", "in db 2"]);
    var _d0 = rd_connect();
    var _g = redis_command(_d0, ["GET", "gmext:db2:probe"]);
    rd_check("db 0 doesn't see db 2's key", _g.ok && is_undefined(_g.value), rd_show_result(_g));
    redis_disconnect(_d0);
    _g = redis_command(_c, ["GET", "gmext:db2:probe"]);
    rd_check("db 2 sees it", _g.ok && _g.value == "in db 2", rd_show_result(_g));
    redis_command(_c, ["DEL", "gmext:db2:probe"]);
};

act_wrong_password = function()
{
    var _c = redis_connect_ex(global.rd_host, global.rd_port, rd_options({ password: "gmext-wrong-password" }));
    var _e = redis_connect_last_error();
    rd_check("wrong password is refused (returns 0)", _c == 0, _e);
    rd_check("redis_connect_last_error explains it", _e != "" && (string_pos("AUTH", _e) > 0 || string_pos("WRONGPASS", _e) > 0 || string_pos("password", _e) > 0), _e);
    if (_c > 0) redis_disconnect(_c);
};

act_acl = function()
{
    var _admin = rd_connect();
    var _r = redis_command(_admin, ["ACL", "SETUSER", "gmext_demo", "reset", "on", ">gmext-pass", "~gmext:*", "+@all"]);
    if (!rd_check("ACL SETUSER gmext_demo (Redis 6+)", _r.ok, rd_show_result(_r))) { redis_disconnect(_admin); return; }

    var _o = new RedisOptions();
    _o.username = "gmext_demo";
    _o.password = "gmext-pass";
    var _c = redis_connect_ex(global.rd_host, global.rd_port, _o);
    if (rd_check("redis_connect_ex(username, password)", _c > 0, redis_connect_last_error()))
    {
        var _w = redis_command(_c, ["ACL", "WHOAMI"]);
        rd_check("ACL WHOAMI", _w.ok && _w.value == "gmext_demo", rd_show_result(_w));
        var _ok = redis_command(_c, ["SET", "gmext:acl", "1"]);
        rd_check("allowed key pattern gmext:*", _ok.ok, rd_show_result(_ok));
        var _no = redis_command(_c, ["SET", "other:acl", "1"]);
        rd_check("other keys are refused (NOPERM)", !_no.ok && string_pos("NOPERM", _no.err) > 0, rd_show_result(_no));
        redis_command(_c, ["DEL", "gmext:acl"]);
        redis_disconnect(_c);
    }
    _o.password = "not-this-one";
    var _bad = redis_connect_ex(global.rd_host, global.rd_port, _o);
    rd_check("ACL user with a wrong password is refused", _bad == 0, redis_connect_last_error());
    redis_command(_admin, ["ACL", "DELUSER", "gmext_demo"]);
    redis_disconnect(_admin);
};

act_unreachable = function()
{
    var _t = get_timer();
    var _c = redis_connect_ex("127.0.0.1", 1, rd_options({ connect_timeout_ms: 500 }));
    var _ms = (get_timer() - _t) / 1000;
    rd_check("nothing listening: returns 0 quickly", _c == 0 && _ms < 1500, $"{round(_ms)} ms: {redis_connect_last_error()}");
    _c = redis_connect("", 6379);
    rd_check("empty host is refused", _c == 0, redis_connect_last_error());
};

act_invalid = function()
{
    rd_check("unknown client: redis_last_error", redis_last_error(987654321) == "Invalid client");
    rd_check("unknown client: redis_disconnect is false", !redis_disconnect(987654321));
    rd_check("unknown client: redis_is_connected is false", !redis_is_connected(987654321));
    var _r = redis_command(987654321, ["PING"]);
    rd_check("unknown client: commands fail", !_r.ok, rd_show_result(_r));
    var _o = new RedisOptions();
    _o.username = "someone";
    var _c = redis_connect_ex(global.rd_host, global.rd_port, _o);
    rd_check("username without password is refused", _c == 0 && string_pos("password", redis_connect_last_error()) > 0, redis_connect_last_error());
};

act_disconnect = function()
{
    var _n = array_length(clients);
    for (var _i = 0; _i < _n; _i++)
    {
        var _c = clients[_i];
        rd_check($"redis_disconnect({_c})", redis_disconnect(_c));
        rd_check($"client {_c} is gone", !redis_is_connected(_c) && redis_last_error(_c) == "Invalid client");
    }
    clients = [];
};

steps = new RdSteps(id, [act_version, act_plain, act_options, act_wrong_password, act_acl, act_unreachable, act_invalid, act_disconnect]);
buttons = [
    ["Run all",                     function() { steps.start(); }],
    ["redis_connect + AUTH",        act_plain],
    ["redis_connect_ex (options)",  act_options],
    ["Wrong password",              act_wrong_password],
    ["ACL user",                    act_acl],
    ["Nothing listening",           act_unreachable],
    ["Unknown client ids",          act_invalid],
    ["Disconnect all",              act_disconnect],
];
if (global.rd_autotest) steps.start();
