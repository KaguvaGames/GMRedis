redis_pubsub_stop();
redis_async_stop();
if (client != 0) redis_disconnect(client);
if (server >= 0) network_destroy(server);
