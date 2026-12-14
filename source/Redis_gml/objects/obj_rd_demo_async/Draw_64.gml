rd_draw_page("Async callbacks", "redis_async_send(client, args, callback): callback({ ok, value, err, request_id }) runs on a later frame (redis_async_command + RedisReply underneath).");
var _y = rd_ui_buttons(24, 80, 350, buttons);
rd_ui_text(24, _y + 10, "worker: " + (redis_async_is_running() ? "running" : "stopped"), redis_async_is_running() ? RD_COL_OK : RD_COL_DIM);
rd_ui_text(24, _y + 34, $"callbacks this scenario: {array_length(results)}", RD_COL_TEXT);
