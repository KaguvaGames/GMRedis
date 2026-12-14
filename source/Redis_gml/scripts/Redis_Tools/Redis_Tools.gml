// GMRedis extension: GML helpers for the byte formats of the native API (see the extension's spec.gmidl).
//
// The first five functions keep the names and behaviour of the Redis_Tools script that GameNetworkingSockets games
// already use (buffer_read_text, redis_pack_argv, redis_read_u64, redis_tlv_decode, redis_call): a game that has its
// own copy keeps it and skips this script, or replaces its copy with this one.
// The rest are new and simpler: redis_command (sync), redis_async_send (async, a callback per request with the decoded
// reply), redis_payload_buffer and redis_message_text (payloads of callback events).

/// @func buffer_read_text(buf, len)
/// @desc Reads `len` bytes at the buffer's position as UTF-8 text (stops at a 0 byte; use redis_tlv_decode's raw
///       buffers for binary data).
function buffer_read_text(buf, len)
{
    if (len <= 0) return "";
    // Copy byte by byte: buffer_copy reads nothing from a grow buffer the extension wrote into (its used size is 0)
    var _tmp = buffer_create(len + 1, buffer_fixed, 1);
    repeat (len) buffer_write(_tmp, buffer_u8, buffer_read(buf, buffer_u8));
    buffer_write(_tmp, buffer_u8, 0);
    buffer_seek(_tmp, buffer_seek_start, 0);
    var _s = buffer_read(_tmp, buffer_string);
    buffer_delete(_tmp);
    return _s;
}

/// @func redis_pack_argv(arr)
/// @desc Creates a buffer in the extension's argvPack format: [u32 len][bytes...] repeated.
///       Each element is a string (or anything string() accepts), or a buffer reference wrapped as
///       { buffer: id, size: bytes } for binary-safe values.
/// @return {Id.Buffer} (delete it)
function redis_pack_argv(arr)
{
    var b = buffer_create(1024, buffer_grow, 1);
    buffer_seek(b, buffer_seek_start, 0);

    var n = array_length(arr);
    for (var i = 0; i < n; i++)
    {
        var a = arr[i];
        if (is_struct(a) && variable_struct_exists(a, "buffer"))
        {
            var _size = variable_struct_exists(a, "size") ? a.size : buffer_get_size(a.buffer);
            buffer_write(b, buffer_u32, _size);
            for (var k = 0; k < _size; k++) buffer_write(b, buffer_u8, buffer_peek(a.buffer, k, buffer_u8));
            continue;
        }
        var s = is_string(a) ? a : string(a);
        buffer_write(b, buffer_u32, string_byte_length(s)); // bytes (UTF-8)
        buffer_write(b, buffer_text, s);                     // the bytes, no terminator
    }
    return b;
}

/// @func redis_read_u64(buf)
/// @desc Reads a little-endian u64 as a number (exact up to 2^53).
function redis_read_u64(buf)
{
    var lo = buffer_read(buf, buffer_u32);
    var hi = buffer_read(buf, buffer_u32);
    return lo + hi * 4294967296.0;
}

/// @func redis_tlv_decode(buf)
/// @desc Decodes one TLV value from the buffer's position. Returns { t, v }:
///       t: Redis_TLVType; v: undefined (NIL), number (INT64, DOUBLE), bool (BOOL), string (STRING, STATUS, ERROR_),
///       array of { t, v } (ARRAY).
function redis_tlv_decode(buf)
{
    var t = buffer_read(buf, buffer_u8);
    switch (t)
    {
        case Redis_TLVType.NIL:
            return { t: t, v: undefined };

        case Redis_TLVType.INT64:
        {
            var lo = buffer_read(buf, buffer_u32);
            var hi = buffer_read(buf, buffer_u32);
            if (hi >= 2147483648) return { t: t, v: lo + (hi - 4294967296) * 4294967296.0 }; // negative
            return { t: t, v: lo + hi * 4294967296.0 };
        }

        case Redis_TLVType.DOUBLE:
            return { t: t, v: buffer_read(buf, buffer_f64) };

        case Redis_TLVType.BOOL:
            return { t: t, v: buffer_read(buf, buffer_u8) != 0 };

        case Redis_TLVType.STRING:
        case Redis_TLVType.ERROR_:
        case Redis_TLVType.STATUS:
        {
            var len = buffer_read(buf, buffer_u32);
            return { t: t, v: buffer_read_text(buf, len) };
        }

        case Redis_TLVType.ARRAY:
        {
            var count = buffer_read(buf, buffer_u32);
            var arr = array_create(count);
            for (var i = 0; i < count; i++) arr[i] = redis_tlv_decode(buf);
            return { t: t, v: arr };
        }
    }
    return { t: t, v: undefined }; // unknown type
}

/// @func redis_call(client, outBuf, argv_array)
/// @desc Runs a command (sync) and decodes the reply.
///       Returns { ok: true, reply: {t, v} } or { ok: false, err: "..." } (Redis error replies are ok: false too).
function redis_call(client, outBuf, argv_array)
{
    var argc = array_length(argv_array);
    var argv = redis_pack_argv(argv_array);

    buffer_seek(outBuf, buffer_seek_start, 0);
    var written = redis_cmd_argv_pack(client, argv, argc, outBuf, buffer_get_size(outBuf));
    if (written < -1)
    {
        // Too small: grow and run it again would repeat the command, so report it instead
        buffer_delete(argv);
        return { ok: false, err: "outBuf too small, need " + string(-written) };
    }
    buffer_delete(argv);

    if (written == -1) return { ok: false, err: "redis_cmd_argv_pack failed: " + redis_last_error(client) };
    if (written == 0) return { ok: false, err: "no reply" };

    buffer_seek(outBuf, buffer_seek_start, 0);
    var tlv = redis_tlv_decode(outBuf);
    if (tlv.t == Redis_TLVType.ERROR_) return { ok: false, err: tlv.v };
    return { ok: true, reply: tlv };
}

// ---------------------------------------------------------------------------------------------------------------------
// New helpers
// ---------------------------------------------------------------------------------------------------------------------

/// @func redis_tlv_value(tlv)
/// @desc A decoded {t, v} tree as plain GML values: arrays of values, strings, numbers, bools, undefined.
///       A nested Redis error becomes the string "ERR ..." (check the top level with redis_command's ok).
function redis_tlv_value(tlv)
{
    if (tlv.t != Redis_TLVType.ARRAY) return tlv.v;
    var n = array_length(tlv.v);
    var out = array_create(n);
    for (var i = 0; i < n; i++) out[i] = redis_tlv_value(tlv.v[i]);
    return out;
}

/// @func redis_command(client, args)
/// @desc Runs one command and waits for the reply (blocks this frame: up to the client's timeout).
///       Returns { ok, value, type, err }: ok false for connection errors and Redis error replies (err has the text).
///       A reply bigger than the shared 64 KB buffer is fetched again into a bigger buffer only for read commands
///       you mark with `_retry_if_big` (commands that change data must not run twice).
/// @param {Real} client
/// @param {Array} args e.g. ["SET", "key", "value"]
/// @param {Bool} [_retry_if_big=false]
function redis_command(client, args, _retry_if_big = false)
{
    static __out = buffer_create(65536, buffer_fixed, 1);
    var _argv = redis_pack_argv(args);
    var _n = redis_cmd_argv_pack(client, _argv, array_length(args), __out, buffer_get_size(__out));
    if (_n < -1 && _retry_if_big)
    {
        buffer_resize(__out, -_n + 1024);
        _n = redis_cmd_argv_pack(client, _argv, array_length(args), __out, buffer_get_size(__out));
    }
    buffer_delete(_argv);

    if (_n == -1) return { ok: false, value: undefined, type: -1, err: redis_last_error(client) };
    if (_n < -1) return { ok: false, value: undefined, type: -1, err: "reply too big: " + string(-_n) + " bytes" };
    if (_n == 0) return { ok: false, value: undefined, type: -1, err: "no reply" };

    buffer_seek(__out, buffer_seek_start, 0);
    var _tlv = redis_tlv_decode(__out);
    var _is_err = _tlv.t == Redis_TLVType.ERROR_;
    return { ok: !_is_err, value: _is_err ? undefined : redis_tlv_value(_tlv), type: _tlv.t, err: _is_err ? _tlv.v : "" };
}

/// @func redis_payload_buffer(payload, size)
/// @desc Copies a payload (RedisReply / RedisMessage) into a shared buffer, sought to 0. undefined if it is gone.
///       The buffer is reused by the next call: read it before.
function redis_payload_buffer(payload, size)
{
    static __buf = buffer_create(65536, buffer_fixed, 1);
    if (buffer_get_size(__buf) < size) buffer_resize(__buf, size + 1024);
    if (redis_payload_read(payload, __buf, 0) < 0) return undefined;
    buffer_seek(__buf, buffer_seek_start, 0);
    return __buf;
}

/// @func redis_async_send(client, args, callback)
/// @desc Runs a command on the worker thread. callback(result) runs once, on a later frame, with
///       { ok, value, type, err, request_id, client }: ok false for connection errors and Redis error replies.
///       Returns the request id, or 0 if it was refused (client 0, no args); then the callback never runs.
/// @param {Real} client
/// @param {Array} args e.g. ["INCR", "score"]
/// @param {Function} callback
function redis_async_send(client, args, callback)
{
    var _argv = redis_pack_argv(args);
    var _ctx = { cb: callback };
    var _rid = redis_async_command(client, _argv, array_length(args), method(_ctx, function(_e) { __redis_async_deliver(_e, cb); }));
    buffer_delete(_argv);
    return _rid;
}

/// Decodes a RedisReply for redis_async_send
function __redis_async_deliver(_e, _cb)
{
    var _r = { ok: false, value: undefined, type: -1, err: _e.error, request_id: _e.request_id, client: _e.client };
    if (_e.ok)
    {
        var _buf = redis_payload_buffer(_e.payload, _e.size);
        if (is_undefined(_buf)) _r.err = "reply dropped (not read within 60 s)";
        else
        {
            var _tlv = redis_tlv_decode(_buf);
            _r.type = _tlv.t;
            if (_tlv.t == Redis_TLVType.ERROR_) _r.err = _tlv.v;
            else { _r.ok = true; _r.value = redis_tlv_value(_tlv); }
        }
    }
    _cb(_r);
}

/// @func redis_message_text(message)
/// @desc A RedisMessage's payload as a string (also for binary messages, read as UTF-8 up to the first 0 byte).
function redis_message_text(message)
{
    if (message.payload == 0) return message.text;
    var _buf = redis_payload_buffer(message.payload, message.size);
    return is_undefined(_buf) ? "" : buffer_read_text(_buf, message.size);
}
