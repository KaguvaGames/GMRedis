redis_async_stop();
if (client != 0)
{
    redis_command(client, ["DEL", "gmext:counter", "gmext:list"]);
    redis_disconnect(client);
}
