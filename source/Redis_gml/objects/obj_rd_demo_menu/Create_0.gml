window_set_caption("GMRedis extension demo");
global.rd_page_log = [];
pages = [
    ["Connect & auth",        rm_rd_connect,  "redis_connect + AUTH, redis_connect_ex with RedisOptions (password, ACL user, db, name), refused logins."],
    ["Commands",              rm_rd_commands, "Strings, numbers, hashes, lists, nil, TTL, UTF-8 and binary values, 200 KB replies, RESP3 doubles and maps."],
    ["Pub/Sub",               rm_rd_pubsub,   "A background subscriber: channels, patterns (room:*), unsubscribe, bursts of messages in order."],
    ["Async callbacks",       rm_rd_async,    "Commands on a worker thread: 200 requests with a callback each, error callbacks, stop with requests queued."],
    ["Errors & reconnects",   rm_rd_errors,   "Error replies, small buffers, timeouts, killed connections: clients and the subscriber reconnect by themselves."],
    ["Phone self-test",       rm_rd_phone,    "No server needed: a fake Redis server in GML on 127.0.0.1 answers async commands and pub/sub."],
];
