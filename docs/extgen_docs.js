/**
 * @function_partial redis_version
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial redis_shutdown
 * @function_end
 */

/**
 * @function_partial redis_payload_read
 * @param {Real} payload
 * @param {Buffer} dest
 * @param {Real} offset
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_payload_free
 * @param {Real} payload
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_connect
 * @param {String} host
 * @param {Real} port
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_connect_ex
 * @param {String} host
 * @param {Real} port
 * @param {Struct.RedisOptions} [options]
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_connect_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial redis_disconnect
 * @param {Real} client
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_is_connected
 * @param {Real} client
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_last_error
 * @param {Real} client
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial redis_set_timeout_ms
 * @param {Real} client
 * @param {Real} timeout_ms
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_cmd_argv_pack
 * @param {Real} client
 * @param {Buffer} argvPack
 * @param {Real} argc
 * @param {Buffer} outBuff
 * @param {Real} outCap
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_cmd_pack_len_last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_command
 * @param {Real} client
 * @param {Buffer} argvPack
 * @param {Real} argc
 * @param {Function} on_reply
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_stop
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_async_is_running
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_async_start
 * @param {Function} func_callback_done
 * @param {Function} func_callback_error
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_async_pending
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_cmd_argv
 * @param {Real} client
 * @param {Real} request_id
 * @param {Buffer} argvPack
 * @param {Real} argc
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_async_poll
 * @param {Buffer} outBuff
 * @param {Real} outCap
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_poll_request_id_last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_poll_client_id_last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_async_poll_payload_len_last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_start_ex
 * @param {String} host
 * @param {Real} port
 * @param {Struct.RedisOptions} [options]
 * @param {Function} on_message
 * @param {Function} on_status
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_stop
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_is_running
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_is_connected
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_last_error
 * @returns {String}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_subscribe
 * @param {String} channel
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_unsubscribe
 * @param {String} channel
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_psubscribe
 * @param {String} pattern
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_punsubscribe
 * @param {String} pattern
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_start
 * @param {String} host
 * @param {Real} port
 * @returns {Bool}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_pending
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_poll
 * @param {Buffer} outBuff
 * @param {Real} outCap
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_poll_channel_len_last
 * @returns {Real}
 * @function_end
 */

/**
 * @function_partial redis_pubsub_poll_payload_len_last
 * @returns {Real}
 * @function_end
 */

/**
 * @struct_partial RedisOptions
 * @member {String} [username]
 * @member {String} [password]
 * @member {Real} [db]
 * @member {Real} [connect_timeout_ms]
 * @member {Real} [command_timeout_ms]
 * @member {String} [client_name]
 * @struct_end
 */

/**
 * @struct_partial RedisReply
 * @member {Real} request_id
 * @member {Real} client
 * @member {Bool} ok
 * @member {String} error
 * @member {Real} payload
 * @member {Real} size
 * @struct_end
 */

/**
 * @struct_partial RedisMessage
 * @member {String} channel
 * @member {String} pattern
 * @member {String} text
 * @member {Real} payload
 * @member {Real} size
 * @struct_end
 */

/**
 * @struct_partial RedisPubSubStatus
 * @member {Bool} connected
 * @member {String} error
 * @struct_end
 */

/**
 * @enum_partial Redis_TLVType
 * @member NIL
 * @member INT64
 * @member DOUBLE
 * @member STRING
 * @member ARRAY
 * @member ERROR_
 * @member STATUS
 * @member BOOL
 * @enum_end
 */

