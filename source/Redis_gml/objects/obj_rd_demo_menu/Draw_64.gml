var _w = display_get_gui_width();
rd_ui_text(_w / 2, 60, "GMRedis", RD_COL_ACCENT, fa_center);
rd_ui_text(_w / 2, 88, obj_rd_demo_app.version, RD_COL_DIM, fa_center);
rd_ui_text(_w / 2, 112, "Server: set GMREDIS_HOST, GMREDIS_PORT and GMREDIS_PASSWORD before starting the game (default 127.0.0.1:6379).", RD_COL_TEXT, fa_center);

var _y = 170;
for (var _i = 0; _i < array_length(pages); _i++)
{
    var _p = pages[_i];
    if (rd_ui_button(_w / 2 - 520, _y, 260, 52, string(_i + 1) + ".  " + _p[0])) room_goto(_p[1]);
    draw_set_colour(RD_COL_DIM);
    draw_text_ext(_w / 2 - 230, _y + 4, _p[2], 20, 760);
    _y += 72;
}
rd_ui_text(_w / 2, _y + 20, "ESC quits.  Every page has 'Run all', which plays its whole scenario and checks the results.", RD_COL_DIM, fa_center);
rd_ui_text(_w / 2, _y + 44, "hiredis (c) Salvatore Sanfilippo, Pieter Noordhuis and contributors, BSD-3-Clause.", RD_COL_DIM, fa_center);
