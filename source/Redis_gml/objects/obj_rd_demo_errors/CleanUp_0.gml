redis_async_stop();
redis_pubsub_stop();
if (victim != 0) { redis_command(victim, ["DEL", "gmext:db3"]); redis_disconnect(victim); }
if (admin != 0) { redis_command(admin, ["DEL", "gmext:list", "gmext:x"]); redis_disconnect(admin); }
if (slow != 0) redis_disconnect(slow);
