/// The fake server's sockets
if (async_load[? "id"] != server && is_undefined(conns[$ string(async_load[? "id"])])) exit;
var _t = async_load[? "type"];
if (_t == network_type_connect)
{
    var _s = async_load[? "socket"];
    conns[$ string(_s)] = { sock: _s, pending: [], sub: false };
    connects++;
}
else if (_t == network_type_disconnect)
{
    variable_struct_remove(conns, string(async_load[? "socket"]));
}
else if (_t == network_type_data)
{
    var _s = async_load[? "id"];
    var _st = conns[$ string(_s)];
    var _b = async_load[? "buffer"], _n = async_load[? "size"];
    buffer_seek(_b, buffer_seek_start, 0);
    repeat (_n) array_push(_st.pending, buffer_read(_b, buffer_u8));
    repeat (1000)
    {
        var _cmd = parse_command(_st.pending);
        if (is_undefined(_cmd)) break;
        array_delete(_st.pending, 0, _cmd.next);
        on_command(_s, _cmd.args);
        if (is_undefined(conns[$ string(_s)])) break;   // CLOSE
    }
}
