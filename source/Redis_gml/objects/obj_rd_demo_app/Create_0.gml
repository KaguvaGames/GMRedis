/// Redis demo app: settings, footer, autotest driver. Persistent: lives across every demo room.
rd_settings_load();
global.rd_page_log = [];
global.rd_pass = 0;
global.rd_fail = 0;
global.rd_page_done = false;

// Unattended run (CI / test machines): GMREDIS_AUTOTEST=1 plays every page's scenario, logs PASS/FAIL lines to
// <save folder>/autotest_log.txt, saves a screenshot of each page and quits.
// The Autotest configuration (phone builds) runs only the phone page, which needs no server outside the device.
global.rd_autotest = GMREDIS_PHONE_TEST || environment_get_variable("GMREDIS_AUTOTEST") != "";
autotest_rooms = GMREDIS_PHONE_TEST ? [rm_rd_phone] : [rm_rd_connect, rm_rd_commands, rm_rd_pubsub, rm_rd_async, rm_rd_errors, rm_rd_phone];
if (global.rd_autotest) exception_unhandled_handler(function(_e)
{
    rd_log("FAIL GML error: " + string(_e.longMessage) + " " + string(_e.stacktrace));
    rd_log($"done pass={global.rd_pass} fail={global.rd_fail + 1}");
    return 0;
});
autotest_index = -1;
autotest_timer = 30;
autotest_page_frames = 0;
if (global.rd_autotest && file_exists(game_save_id + "redis_autotest_log.txt")) file_delete(game_save_id + "redis_autotest_log.txt");

version = redis_version();
if (is_undefined(version)) version = "GMRedis extension not available on this platform";
server = global.rd_host + ":" + string(global.rd_port) + (global.rd_password != "" ? " (password)" : "");

// One reachability check at start (the pages connect on their own; the phone page brings its own server)
server_ok = true;
server_error = "";
if (!GMREDIS_PHONE_TEST)
{
    var _c = rd_connect();
    server_ok = (_c != 0);
    server_error = server_ok ? "" : redis_connect_last_error();
    if (server_ok) redis_disconnect(_c);
}

if (global.rd_autotest) rd_log($"autotest start: {version}, server {server} reachable={server_ok} {server_error}, os={os_type}");
