if (client != 0)
{
    var _args = ["DEL"];
    for (var _i = 0; _i < array_length(keys); _i++) array_push(_args, keys[_i]);
    redis_command(client, _args);
    redis_disconnect(client);
}
