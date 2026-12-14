// Footer: extension version, server, results so far
var _w = display_get_gui_width(), _h = display_get_gui_height();
draw_set_colour(c_black);
draw_set_alpha(0.6);
draw_rectangle(0, _h - 30, _w, _h, false);
draw_set_alpha(1);
rd_ui_text(12, _h - 25, version + "   |   server " + server + "   " + (server_ok ? "reachable" : "NOT reachable: " + server_error), server_ok ? RD_COL_DIM : RD_COL_BAD);
if (global.rd_pass + global.rd_fail > 0) rd_ui_text(_w - 12, _h - 25, $"checks: {global.rd_pass} passed, {global.rd_fail} failed", global.rd_fail ? RD_COL_BAD : RD_COL_OK, fa_right);
