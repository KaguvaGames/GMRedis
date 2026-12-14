rd_draw_page("Errors & reconnects", "A failed command is never retried (it may have run); the next one reconnects. The subscriber reconnects alone.");
var _y = rd_ui_buttons(24, 80, 350, buttons);
rd_ui_text(24, _y + 10, "victim client: " + (redis_is_connected(victim) ? "connected" : "disconnected (next command reconnects)"), redis_is_connected(victim) ? RD_COL_OK : RD_COL_BAD);
