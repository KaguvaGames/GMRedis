// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMRedisInternal_native.h"
#include "GMRedisInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRedis_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

static std::queue<gm::wire::GMBuffer> __buffer_queue;

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRedis_queue_buffer(char* __arg_buffer, double __arg_buffer_length)
{
    gm::wire::GMBuffer __buff{__arg_buffer, static_cast<uint64_t>(__arg_buffer_length)};
    __buffer_queue.push(__buff);

    return 1.0;
}

GMEXPORT char* __EXT_NATIVE__redis_version()
{
    static std::string __result;
    __result = redis_version();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__redis_shutdown()
{
    redis_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__redis_payload_read(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: payload, type: Int32
    std::int32_t payload = gm::wire::codec::readValue<std::int32_t>(__br);

    // field: dest, type: Buffer
    gm::wire::GMBuffer dest = __buffer_queue.front();
    __buffer_queue.pop();

    // field: offset, type: Int32
    std::int32_t offset = gm::wire::codec::readValue<std::int32_t>(__br);

    auto&& __result = redis_payload_read(payload, dest, offset);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_payload_free(double payload)
{
    auto&& __result = redis_payload_free(static_cast<std::int32_t>(payload));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_connect(char* host, double port, char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = redis_connect(host, static_cast<std::uint32_t>(port));
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__redis_connect_ex(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: host, type: String
    std::string_view host = gm::wire::codec::readValue<std::string_view>(__br);

    // field: port, type: UInt32
    std::uint32_t port = gm::wire::codec::readValue<std::uint32_t>(__br);

    // field: options, type: optional<struct RedisOptions>
    std::optional<gm_structs::RedisOptions> options = gm::wire::codec::readOptional<gm_structs::RedisOptions>(__br);

    auto&& __result = redis_connect_ex(host, port, options);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT char* __EXT_NATIVE__redis_connect_last_error()
{
    static std::string __result;
    __result = redis_connect_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__redis_disconnect(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    auto&& __result = redis_disconnect(client);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_is_connected(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    auto&& __result = redis_is_connected(client);
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__redis_last_error(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    static std::string __result;
    __result = redis_last_error(client);
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__redis_set_timeout_ms(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    // field: timeout_ms, type: UInt32
    std::uint32_t timeout_ms = gm::wire::codec::readValue<std::uint32_t>(__br);

    auto&& __result = redis_set_timeout_ms(client, timeout_ms);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_cmd_argv_pack(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    // field: argvPack, type: Buffer
    gm::wire::GMBuffer argvPack = __buffer_queue.front();
    __buffer_queue.pop();

    // field: argc, type: UInt32
    std::uint32_t argc = gm::wire::codec::readValue<std::uint32_t>(__br);

    // field: outBuff, type: Buffer
    gm::wire::GMBuffer outBuff = __buffer_queue.front();
    __buffer_queue.pop();

    // field: outCap, type: Float64
    double outCap = gm::wire::codec::readValue<double>(__br);

    auto&& __result = redis_cmd_argv_pack(client, argvPack, argc, outBuff, outCap);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_cmd_pack_len_last()
{
    auto&& __result = redis_cmd_pack_len_last();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_command(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    // field: argvPack, type: Buffer
    gm::wire::GMBuffer argvPack = __buffer_queue.front();
    __buffer_queue.pop();

    // field: argc, type: UInt32
    std::uint32_t argc = gm::wire::codec::readValue<std::uint32_t>(__br);

    // field: on_reply, type: Function
    gm::wire::GMFunction on_reply = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = redis_async_command(client, argvPack, argc, on_reply);
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__redis_async_stop()
{
    auto&& __result = redis_async_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_is_running()
{
    auto&& __result = redis_async_is_running();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_start(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: func_callback_done, type: Function
    gm::wire::GMFunction func_callback_done = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: func_callback_error, type: Function
    gm::wire::GMFunction func_callback_error = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = redis_async_start(func_callback_done, func_callback_error);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_pending()
{
    auto&& __result = redis_async_pending();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_cmd_argv(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: client, type: UInt64
    std::uint64_t client = gm::wire::codec::readValue<std::uint64_t>(__br);

    // field: request_id, type: UInt64
    std::uint64_t request_id = gm::wire::codec::readValue<std::uint64_t>(__br);

    // field: argvPack, type: Buffer
    gm::wire::GMBuffer argvPack = __buffer_queue.front();
    __buffer_queue.pop();

    // field: argc, type: UInt32
    std::uint32_t argc = gm::wire::codec::readValue<std::uint32_t>(__br);

    auto&& __result = redis_async_cmd_argv(client, request_id, argvPack, argc);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_poll(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: outBuff, type: Buffer
    gm::wire::GMBuffer outBuff = __buffer_queue.front();
    __buffer_queue.pop();

    // field: outCap, type: Float64
    double outCap = gm::wire::codec::readValue<double>(__br);

    auto&& __result = redis_async_poll(outBuff, outCap);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_async_poll_request_id_last(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = redis_async_poll_request_id_last();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__redis_async_poll_client_id_last(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = redis_async_poll_client_id_last();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: UInt64
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__redis_async_poll_payload_len_last()
{
    auto&& __result = redis_async_poll_payload_len_last();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_start_ex(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: host, type: String
    std::string_view host = gm::wire::codec::readValue<std::string_view>(__br);

    // field: port, type: UInt32
    std::uint32_t port = gm::wire::codec::readValue<std::uint32_t>(__br);

    // field: options, type: optional<struct RedisOptions>
    std::optional<gm_structs::RedisOptions> options = gm::wire::codec::readOptional<gm_structs::RedisOptions>(__br);

    // field: on_message, type: Function
    gm::wire::GMFunction on_message = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    // field: on_status, type: Function
    gm::wire::GMFunction on_status = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    auto&& __result = redis_pubsub_start_ex(host, port, options, on_message, on_status);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_stop()
{
    auto&& __result = redis_pubsub_stop();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_is_running()
{
    auto&& __result = redis_pubsub_is_running();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_is_connected()
{
    auto&& __result = redis_pubsub_is_connected();
    return static_cast<double>(__result);
}

GMEXPORT char* __EXT_NATIVE__redis_pubsub_last_error()
{
    static std::string __result;
    __result = redis_pubsub_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_subscribe(char* channel)
{
    auto&& __result = redis_pubsub_subscribe(channel);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_unsubscribe(char* channel)
{
    auto&& __result = redis_pubsub_unsubscribe(channel);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_psubscribe(char* pattern)
{
    auto&& __result = redis_pubsub_psubscribe(pattern);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_punsubscribe(char* pattern)
{
    auto&& __result = redis_pubsub_punsubscribe(pattern);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_start(char* host, double port)
{
    auto&& __result = redis_pubsub_start(host, static_cast<std::uint32_t>(port));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_pending()
{
    auto&& __result = redis_pubsub_pending();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_poll(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: outBuff, type: Buffer
    gm::wire::GMBuffer outBuff = __buffer_queue.front();
    __buffer_queue.pop();

    // field: outCap, type: Float64
    double outCap = gm::wire::codec::readValue<double>(__br);

    auto&& __result = redis_pubsub_poll(outBuff, outCap);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_poll_channel_len_last()
{
    auto&& __result = redis_pubsub_poll_channel_len_last();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__redis_pubsub_poll_payload_len_last()
{
    auto&& __result = redis_pubsub_poll_payload_len_last();
    return static_cast<double>(__result);
}

