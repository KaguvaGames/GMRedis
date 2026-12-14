// ##### extgen :: Auto-generated file do not edit!! #####

// #####################################################################
// # Macros
// #####################################################################

// #####################################################################
// # Enums
// #####################################################################

enum Redis_TLVType
{
    NIL = 0,
    INT64 = 1,
    DOUBLE = 2,
    STRING = 3,
    ARRAY = 4,
    ERROR_ = 5,
    STATUS = 6,
    BOOL = 7
}

// #####################################################################
// # Constructors
// #####################################################################

/**
 * @returns {Struct.RedisOptions}
 */
function RedisOptions() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1278418890;

    self.username = undefined;
    self.password = undefined;
    self.db = undefined;
    self.connect_timeout_ms = undefined;
    self.command_timeout_ms = undefined;
    self.client_name = undefined;

}

/**
 * @returns {Struct.RedisReply}
 */
function RedisReply() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 1877529328;

    self.request_id = undefined;
    self.client = undefined;
    self.ok = undefined;
    self.error = undefined;
    self.payload = undefined;
    self.size = undefined;

}

/**
 * @returns {Struct.RedisMessage}
 */
function RedisMessage() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 2085492531;

    self.channel = undefined;
    self.pattern = undefined;
    self.text = undefined;
    self.payload = undefined;
    self.size = undefined;

}

/**
 * @returns {Struct.RedisPubSubStatus}
 */
function RedisPubSubStatus() constructor
{
    /**
     * Internally generated hash for quick validation
     * @ignore
     */
    static __uid = 267495161;

    self.connected = undefined;
    self.error = undefined;

}

// #####################################################################
// # Codecs
// #####################################################################

/**
 * @func __RedisOptions_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RedisOptions} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RedisOptions_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: username, type: optional<String>
        if (is_undefined(self.username))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.username)) show_error($"{_where} :: self.username expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.username));
            buffer_write(_buffer, buffer_string, self.username);
        }

        // field: password, type: optional<String>
        if (is_undefined(self.password))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.password)) show_error($"{_where} :: self.password expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.password));
            buffer_write(_buffer, buffer_string, self.password);
        }

        // field: db, type: optional<Int32>
        if (is_undefined(self.db))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.db)) show_error($"{_where} :: self.db expected number", true);
            buffer_write(_buffer, buffer_s32, self.db);
        }

        // field: connect_timeout_ms, type: optional<Int32>
        if (is_undefined(self.connect_timeout_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.connect_timeout_ms)) show_error($"{_where} :: self.connect_timeout_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.connect_timeout_ms);
        }

        // field: command_timeout_ms, type: optional<Int32>
        if (is_undefined(self.command_timeout_ms))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_numeric(self.command_timeout_ms)) show_error($"{_where} :: self.command_timeout_ms expected number", true);
            buffer_write(_buffer, buffer_s32, self.command_timeout_ms);
        }

        // field: client_name, type: optional<String>
        if (is_undefined(self.client_name))
        {
            buffer_write(_buffer, buffer_bool, false);
        }
        else
        {
            buffer_write(_buffer, buffer_bool, true);
            if (!is_string(self.client_name)) show_error($"{_where} :: self.client_name expected string", true);
            buffer_write(_buffer, buffer_u32, string_byte_length(self.client_name));
            buffer_write(_buffer, buffer_string, self.client_name);
        }

    }
}

/**
 * @func __RedisOptions_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RedisOptions}
 * @ignore
 */
function __RedisOptions_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RedisOptions();
    with (_inst)
    {
        // field: username, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.username = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.username = undefined;
        }

        // field: password, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.password = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.password = undefined;
        }

        // field: db, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.db = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.db = undefined;
        }

        // field: connect_timeout_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.connect_timeout_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.connect_timeout_ms = undefined;
        }

        // field: command_timeout_ms, type: optional<Int32>
        if (buffer_read(_buffer, buffer_bool))
        {
            self.command_timeout_ms = buffer_read(_buffer, buffer_s32);
        }
        else
        {
            self.command_timeout_ms = undefined;
        }

        // field: client_name, type: optional<String>
        if (buffer_read(_buffer, buffer_bool))
        {
            buffer_read(_buffer, buffer_u32);
            self.client_name = buffer_read(_buffer, buffer_string);
        }
        else
        {
            self.client_name = undefined;
        }

    }

    return _inst;
}

/**
 * @func __RedisReply_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RedisReply} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RedisReply_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: request_id, type: Float64
        if (!is_numeric(self.request_id)) show_error($"{_where} :: self.request_id expected number", true);
        buffer_write(_buffer, buffer_f64, self.request_id);

        // field: client, type: Float64
        if (!is_numeric(self.client)) show_error($"{_where} :: self.client expected number", true);
        buffer_write(_buffer, buffer_f64, self.client);

        // field: ok, type: Bool
        if (!is_bool(self.ok)) show_error($"{_where} :: self.ok expected bool", true);
        buffer_write(_buffer, buffer_bool, self.ok);

        // field: error, type: String
        if (!is_string(self.error)) show_error($"{_where} :: self.error expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.error));
        buffer_write(_buffer, buffer_string, self.error);

        // field: payload, type: Int32
        if (!is_numeric(self.payload)) show_error($"{_where} :: self.payload expected number", true);
        buffer_write(_buffer, buffer_s32, self.payload);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

    }
}

/**
 * @func __RedisReply_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RedisReply}
 * @ignore
 */
function __RedisReply_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RedisReply();
    with (_inst)
    {
        // field: request_id, type: Float64
        self.request_id = buffer_read(_buffer, buffer_f64);

        // field: client, type: Float64
        self.client = buffer_read(_buffer, buffer_f64);

        // field: ok, type: Bool
        self.ok = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: String
        buffer_read(_buffer, buffer_u32);
        self.error = buffer_read(_buffer, buffer_string);

        // field: payload, type: Int32
        self.payload = buffer_read(_buffer, buffer_s32);

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __RedisMessage_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RedisMessage} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RedisMessage_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: channel, type: String
        if (!is_string(self.channel)) show_error($"{_where} :: self.channel expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.channel));
        buffer_write(_buffer, buffer_string, self.channel);

        // field: pattern, type: String
        if (!is_string(self.pattern)) show_error($"{_where} :: self.pattern expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.pattern));
        buffer_write(_buffer, buffer_string, self.pattern);

        // field: text, type: String
        if (!is_string(self.text)) show_error($"{_where} :: self.text expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.text));
        buffer_write(_buffer, buffer_string, self.text);

        // field: payload, type: Int32
        if (!is_numeric(self.payload)) show_error($"{_where} :: self.payload expected number", true);
        buffer_write(_buffer, buffer_s32, self.payload);

        // field: size, type: Int32
        if (!is_numeric(self.size)) show_error($"{_where} :: self.size expected number", true);
        buffer_write(_buffer, buffer_s32, self.size);

    }
}

/**
 * @func __RedisMessage_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RedisMessage}
 * @ignore
 */
function __RedisMessage_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RedisMessage();
    with (_inst)
    {
        // field: channel, type: String
        buffer_read(_buffer, buffer_u32);
        self.channel = buffer_read(_buffer, buffer_string);

        // field: pattern, type: String
        buffer_read(_buffer, buffer_u32);
        self.pattern = buffer_read(_buffer, buffer_string);

        // field: text, type: String
        buffer_read(_buffer, buffer_u32);
        self.text = buffer_read(_buffer, buffer_string);

        // field: payload, type: Int32
        self.payload = buffer_read(_buffer, buffer_s32);

        // field: size, type: Int32
        self.size = buffer_read(_buffer, buffer_s32);

    }

    return _inst;
}

/**
 * @func __RedisPubSubStatus_encode(_inst, _buffer, _offset, _where)
 * @param {Struct.RedisPubSubStatus} _inst
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @param {String} _where
 * @ignore
 */
function __RedisPubSubStatus_encode(_inst, _buffer, _offset, _where = _GMFUNCTION_)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);
    with (_inst)
    {
        // field: connected, type: Bool
        if (!is_bool(self.connected)) show_error($"{_where} :: self.connected expected bool", true);
        buffer_write(_buffer, buffer_bool, self.connected);

        // field: error, type: String
        if (!is_string(self.error)) show_error($"{_where} :: self.error expected string", true);
        buffer_write(_buffer, buffer_u32, string_byte_length(self.error));
        buffer_write(_buffer, buffer_string, self.error);

    }
}

/**
 * @func __RedisPubSubStatus_decode(_buffer, _offset)
 * @param {Id.Buffer} _buffer
 * @param {Real} _offset
 * @returns {Struct.RedisPubSubStatus}
 * @ignore
 */
function __RedisPubSubStatus_decode(_buffer, _offset)
{
    buffer_seek(_buffer, buffer_seek_start, _offset);

    var _inst = new RedisPubSubStatus();
    with (_inst)
    {
        // field: connected, type: Bool
        self.connected = bool(buffer_read(_buffer, buffer_bool));

        // field: error, type: String
        buffer_read(_buffer, buffer_u32);
        self.error = buffer_read(_buffer, buffer_string);

    }

    return _inst;
}

// #####################################################################
// # Functions
// #####################################################################

// Skipping function redis_version (no wrapper is required)


// Skipping function redis_shutdown (no wrapper is required)


/**
 * @param {Real} _payload
 * @param {Id.Buffer} _dest
 * @param {Real} _offset
 * @returns {Real}
 */
function redis_payload_read(_payload, _dest, _offset)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _payload, type: Int32
    if (!is_numeric(_payload)) show_error($"{_GMFUNCTION_} :: _payload expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _payload);

    // param: _dest, type: Buffer
    if (!buffer_exists(_dest)) show_error($"{_GMFUNCTION_} :: _dest expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_dest), buffer_get_size(_dest));

    // param: _offset, type: Int32
    if (!is_numeric(_offset)) show_error($"{_GMFUNCTION_} :: _offset expected number", true);
    buffer_write(__args_buffer__, buffer_s32, _offset);

    var __return_value__ = __redis_payload_read(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function redis_payload_free (no wrapper is required)


/**
 * @param {String} _host
 * @param {Real} _port
 * @returns {Real}
 */
function redis_connect(_host, _port)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __redis_connect(_host, _port, buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

/**
 * @param {String} _host
 * @param {Real} _port
 * @param {Struct.RedisOptions} _options
 * @returns {Real}
 */
function redis_connect_ex(_host, _port, _options)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _host, type: String
    if (!is_string(_host)) show_error($"{_GMFUNCTION_} :: _host expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_host));
    buffer_write(__args_buffer__, buffer_string, _host);

    // param: _port, type: UInt32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _port);

    // param: _options, type: optional<struct RedisOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1278418890) show_error($"{_GMFUNCTION_} :: _options expected RedisOptions", true);
        __RedisOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __redis_connect_ex(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

// Skipping function redis_connect_last_error (no wrapper is required)


/**
 * @param {Real} _client
 * @returns {Bool}
 */
function redis_disconnect(_client)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    var __return_value__ = __redis_disconnect(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Real} _client
 * @returns {Bool}
 */
function redis_is_connected(_client)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    var __return_value__ = __redis_is_connected(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Real} _client
 * @returns {String}
 */
function redis_last_error(_client)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    var __return_value__ = __redis_last_error(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @param {Real} _client
 * @param {Real} _timeout_ms
 * @returns {Bool}
 */
function redis_set_timeout_ms(_client, _timeout_ms)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    // param: _timeout_ms, type: UInt32
    if (!is_numeric(_timeout_ms)) show_error($"{_GMFUNCTION_} :: _timeout_ms expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _timeout_ms);

    var __return_value__ = __redis_set_timeout_ms(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Real} _client
 * @param {Id.Buffer} _argvPack
 * @param {Real} _argc
 * @param {Id.Buffer} _outBuff
 * @param {Real} _outCap
 * @returns {Real}
 */
function redis_cmd_argv_pack(_client, _argvPack, _argc, _outBuff, _outCap)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    // param: _argvPack, type: Buffer
    if (!buffer_exists(_argvPack)) show_error($"{_GMFUNCTION_} :: _argvPack expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_argvPack), buffer_get_size(_argvPack));

    // param: _argc, type: UInt32
    if (!is_numeric(_argc)) show_error($"{_GMFUNCTION_} :: _argc expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _argc);

    // param: _outBuff, type: Buffer
    if (!buffer_exists(_outBuff)) show_error($"{_GMFUNCTION_} :: _outBuff expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_outBuff), buffer_get_size(_outBuff));

    // param: _outCap, type: Float64
    if (!is_numeric(_outCap)) show_error($"{_GMFUNCTION_} :: _outCap expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _outCap);

    var __return_value__ = __redis_cmd_argv_pack(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function redis_cmd_pack_len_last (no wrapper is required)


/**
 * @param {Real} _client
 * @param {Id.Buffer} _argvPack
 * @param {Real} _argc
 * @param {Function} _on_reply
 * @returns {Real}
 */
function redis_async_command(_client, _argvPack, _argc, _on_reply)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRedis_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    // param: _argvPack, type: Buffer
    if (!buffer_exists(_argvPack)) show_error($"{_GMFUNCTION_} :: _argvPack expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_argvPack), buffer_get_size(_argvPack));

    // param: _argc, type: UInt32
    if (!is_numeric(_argc)) show_error($"{_GMFUNCTION_} :: _argc expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _argc);

    // param: _on_reply, type: Function
    if (!is_callable(_on_reply)) show_error($"{_GMFUNCTION_} :: _on_reply expected callable type", true);
    var _on_reply_handle = __ext_core_function_register(_on_reply, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_reply_handle);

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __redis_async_command(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__), buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

// Skipping function redis_async_stop (no wrapper is required)


// Skipping function redis_async_is_running (no wrapper is required)


/**
 * @param {Function} _func_callback_done
 * @param {Function} _func_callback_error
 * @returns {Bool}
 */
function redis_async_start(_func_callback_done, _func_callback_error)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRedis_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _func_callback_done, type: Function
    if (!is_callable(_func_callback_done)) show_error($"{_GMFUNCTION_} :: _func_callback_done expected callable type", true);
    var _func_callback_done_handle = __ext_core_function_register(_func_callback_done, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _func_callback_done_handle);

    // param: _func_callback_error, type: Function
    if (!is_callable(_func_callback_error)) show_error($"{_GMFUNCTION_} :: _func_callback_error expected callable type", true);
    var _func_callback_error_handle = __ext_core_function_register(_func_callback_error, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _func_callback_error_handle);

    var __return_value__ = __redis_async_start(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function redis_async_pending (no wrapper is required)


/**
 * @param {Real} _client
 * @param {Real} _request_id
 * @param {Id.Buffer} _argvPack
 * @param {Real} _argc
 * @returns {Bool}
 */
function redis_async_cmd_argv(_client, _request_id, _argvPack, _argc)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _client, type: UInt64
    if (!is_numeric(_client)) show_error($"{_GMFUNCTION_} :: _client expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _client);

    // param: _request_id, type: UInt64
    if (!is_numeric(_request_id)) show_error($"{_GMFUNCTION_} :: _request_id expected number", true);
    buffer_write(__args_buffer__, buffer_u64, _request_id);

    // param: _argvPack, type: Buffer
    if (!buffer_exists(_argvPack)) show_error($"{_GMFUNCTION_} :: _argvPack expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_argvPack), buffer_get_size(_argvPack));

    // param: _argc, type: UInt32
    if (!is_numeric(_argc)) show_error($"{_GMFUNCTION_} :: _argc expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _argc);

    var __return_value__ = __redis_async_cmd_argv(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

/**
 * @param {Id.Buffer} _outBuff
 * @param {Real} _outCap
 * @returns {Real}
 */
function redis_async_poll(_outBuff, _outCap)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _outBuff, type: Buffer
    if (!buffer_exists(_outBuff)) show_error($"{_GMFUNCTION_} :: _outBuff expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_outBuff), buffer_get_size(_outBuff));

    // param: _outCap, type: Float64
    if (!is_numeric(_outCap)) show_error($"{_GMFUNCTION_} :: _outCap expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _outCap);

    var __return_value__ = __redis_async_poll(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

/**
 * @returns {Real}
 */
function redis_async_poll_request_id_last()
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __redis_async_poll_request_id_last(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

/**
 * @returns {Real}
 */
function redis_async_poll_client_id_last()
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __ret_buffer__ = __ext_core_get_ret_buffer();

    var __return_value__ = __redis_async_poll_client_id_last(buffer_get_address(__ret_buffer__), buffer_get_size(__ret_buffer__));

    var __result__ = undefined;
    __result__ = buffer_read(__ret_buffer__, buffer_u64);
    return __result__;
}

// Skipping function redis_async_poll_payload_len_last (no wrapper is required)


/**
 * @param {String} _host
 * @param {Real} _port
 * @param {Struct.RedisOptions} _options
 * @param {Function} _on_message
 * @param {Function} _on_status
 * @returns {Bool}
 */
function redis_pubsub_start_ex(_host, _port, _options, _on_message, _on_status)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __dispatcher__ = __GMRedis_get_dispatcher();

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _host, type: String
    if (!is_string(_host)) show_error($"{_GMFUNCTION_} :: _host expected string", true);
    buffer_write(__args_buffer__, buffer_u32, string_byte_length(_host));
    buffer_write(__args_buffer__, buffer_string, _host);

    // param: _port, type: UInt32
    if (!is_numeric(_port)) show_error($"{_GMFUNCTION_} :: _port expected number", true);
    buffer_write(__args_buffer__, buffer_u32, _port);

    // param: _options, type: optional<struct RedisOptions>
    if (is_undefined(_options))
    {
        buffer_write(__args_buffer__, buffer_bool, false);
    }
    else
    {
        buffer_write(__args_buffer__, buffer_bool, true);
        if (_options.__uid != 1278418890) show_error($"{_GMFUNCTION_} :: _options expected RedisOptions", true);
        __RedisOptions_encode(_options, __args_buffer__, buffer_tell(__args_buffer__), _GMFUNCTION_);
    }

    // param: _on_message, type: Function
    if (!is_callable(_on_message)) show_error($"{_GMFUNCTION_} :: _on_message expected callable type", true);
    var _on_message_handle = __ext_core_function_register(_on_message, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_message_handle);

    // param: _on_status, type: Function
    if (!is_callable(_on_status)) show_error($"{_GMFUNCTION_} :: _on_status expected callable type", true);
    var _on_status_handle = __ext_core_function_register(_on_status, __dispatcher__);
    buffer_write(__args_buffer__, buffer_u64, _on_status_handle);

    var __return_value__ = __redis_pubsub_start_ex(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return bool(__return_value__);
}

// Skipping function redis_pubsub_stop (no wrapper is required)


// Skipping function redis_pubsub_is_running (no wrapper is required)


// Skipping function redis_pubsub_is_connected (no wrapper is required)


// Skipping function redis_pubsub_last_error (no wrapper is required)


// Skipping function redis_pubsub_subscribe (no wrapper is required)


// Skipping function redis_pubsub_unsubscribe (no wrapper is required)


// Skipping function redis_pubsub_psubscribe (no wrapper is required)


// Skipping function redis_pubsub_punsubscribe (no wrapper is required)


// Skipping function redis_pubsub_start (no wrapper is required)


// Skipping function redis_pubsub_pending (no wrapper is required)


/**
 * @param {Id.Buffer} _outBuff
 * @param {Real} _outCap
 * @returns {Real}
 */
function redis_pubsub_poll(_outBuff, _outCap)
{
    var __available__ = __GMRedis_is_available();
    if (!__available__) return;

    var __args_buffer__ = __ext_core_get_args_buffer();

    // param: _outBuff, type: Buffer
    if (!buffer_exists(_outBuff)) show_error($"{_GMFUNCTION_} :: _outBuff expected Id.Buffer", true);
    __GMRedis_queue_buffer(buffer_get_address(_outBuff), buffer_get_size(_outBuff));

    // param: _outCap, type: Float64
    if (!is_numeric(_outCap)) show_error($"{_GMFUNCTION_} :: _outCap expected number", true);
    buffer_write(__args_buffer__, buffer_f64, _outCap);

    var __return_value__ = __redis_pubsub_poll(buffer_get_address(__args_buffer__), buffer_tell(__args_buffer__));

    return __return_value__;
}

// Skipping function redis_pubsub_poll_channel_len_last (no wrapper is required)


// Skipping function redis_pubsub_poll_payload_len_last (no wrapper is required)


/// @ignore
function __GMRedis_get_decoders()
{
    static __decoders__ = [
        __RedisOptions_decode,
        __RedisReply_decode,
        __RedisMessage_decode,
        __RedisPubSubStatus_decode
    ];
    return __decoders__;
}
/// @ignore
function __GMRedis_get_dispatcher()
{
    static __dispatcher__ = new __GMNativeFunctionDispatcher(__GMRedis_invocation_handler, __GMRedis_get_decoders());
    return __dispatcher__;
}
/// @ignore
function __GMRedis_is_available()
{
    static __available__ = extension_exists("GMRedis");
    return __available__;
}
// #####################################################################
// # Exports
// #####################################################################

#export Redis_TLVType, RedisOptions, RedisReply, RedisMessage, RedisPubSubStatus, redis_payload_read, redis_connect, redis_connect_ex, redis_disconnect, redis_is_connected, redis_last_error, redis_set_timeout_ms, redis_cmd_argv_pack, redis_async_command, redis_async_start, redis_async_cmd_argv, redis_async_poll, redis_async_poll_request_id_last, redis_async_poll_client_id_last, redis_pubsub_start_ex, redis_pubsub_poll
