rd_draw_page("Phone self-test", "A fake Redis server in GML on 127.0.0.1: async commands, payloads, timeouts, pub/sub and reconnects with no server outside the device.");
var _y = rd_ui_buttons(24, 80, 350, buttons);
rd_ui_text(24, _y + 10, "fake server: " + (server >= 0 ? "127.0.0.1:" + string(port) : "not listening") + $", connections {connects}", server >= 0 ? RD_COL_OK : RD_COL_BAD);
