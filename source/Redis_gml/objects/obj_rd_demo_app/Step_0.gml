if (keyboard_check_pressed(vk_escape))
{
    if (room != rm_rd_menu) room_goto(rm_rd_menu);
    else game_end();
}

if (!global.rd_autotest) exit;

if (autotest_index < 0)
{
    if (--autotest_timer > 0) exit;
    if (!server_ok)
    {
        rd_check("server reachable", false, server_error);
        rd_log($"done pass={global.rd_pass} fail={global.rd_fail}");
        global.rd_autotest = false;
        game_end();
        exit;
    }
}
else
{
    autotest_page_frames++;
    if (!global.rd_page_done && autotest_page_frames < 60 * 300) exit;
    if (!global.rd_page_done) rd_check("page finished in 5 minutes", false);
    screen_save(game_save_id + "redis_autotest_" + room_get_name(room) + ".png");
}

autotest_index++;
if (autotest_index < array_length(autotest_rooms))
{
    global.rd_page_done = false;
    autotest_page_frames = 0;
    room_goto(autotest_rooms[autotest_index]);
}
else
{
    rd_log($"done pass={global.rd_pass} fail={global.rd_fail}");
    global.rd_autotest = false;   // iOS ignores game_end: the app stays open, so stop here
    game_end();
}
