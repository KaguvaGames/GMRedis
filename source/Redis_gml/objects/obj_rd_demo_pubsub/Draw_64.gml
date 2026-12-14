rd_draw_page("Pub/Sub", "redis_pubsub_start_ex(host, port, options, on_message, on_status) + subscribe / psubscribe: on_message runs for every message.");
var _y = rd_ui_buttons(24, 80, 350, buttons);
var _state = redis_pubsub_is_running() ? (redis_pubsub_is_connected() ? "running, connected" : "running, reconnecting") : "stopped";
rd_ui_text(24, _y + 10, "subscriber: " + _state, redis_pubsub_is_connected() ? RD_COL_OK : RD_COL_DIM);
rd_ui_text(24, _y + 34, $"messages received: {array_length(msgs)}", RD_COL_TEXT);
var _n = array_length(msgs);
for (var _i = max(0, _n - 8); _i < _n; _i++) rd_ui_text(24, _y + 64 + (_i - max(0, _n - 8)) * 22, msgs[_i].channel + ": " + string_copy(msgs[_i].text, 1, 28), RD_COL_DIM);
