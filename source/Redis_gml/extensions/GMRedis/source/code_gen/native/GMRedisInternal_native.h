// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include <cstdint>
#include <string_view>
#include <vector>
#include <array>
#include <optional>
#include "core/GMExtWire.h"

namespace gm_consts
{
}


namespace gm_enums
{
    enum class Redis_TLVType : std::int64_t
    {
        NIL = 0,
        INT64 = 1,
        DOUBLE = 2,
        STRING = 3,
        ARRAY = 4,
        ERROR_ = 5,
        STATUS = 6,
        BOOL = 7
    };

}


namespace gm_structs
{
    struct RedisOptions;
    struct RedisReply;
    struct RedisMessage;
    struct RedisPubSubStatus;

    struct RedisOptions
    {
        std::optional<std::string> username;
        std::optional<std::string> password;
        std::optional<std::int32_t> db;
        std::optional<std::int32_t> connect_timeout_ms;
        std::optional<std::int32_t> command_timeout_ms;
        std::optional<std::string> client_name;
    };

    struct RedisReply
    {
        double request_id;
        double client;
        bool ok;
        std::string error;
        std::int32_t payload;
        std::int32_t size;
    };

    struct RedisMessage
    {
        std::string channel;
        std::string pattern;
        std::string text;
        std::int32_t payload;
        std::int32_t size;
    };

    struct RedisPubSubStatus
    {
        bool connected;
        std::string error;
    };

}

namespace gm::wire::codec
{
    template<>
    inline void writeValue<gm_structs::RedisOptions>(gm::byteio::IByteWriter& _buf, const gm_structs::RedisOptions& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.username);
        gm::wire::codec::writeValue(_buf, obj.password);
        gm::wire::codec::writeValue(_buf, obj.db);
        gm::wire::codec::writeValue(_buf, obj.connect_timeout_ms);
        gm::wire::codec::writeValue(_buf, obj.command_timeout_ms);
        gm::wire::codec::writeValue(_buf, obj.client_name);
    }

    template<>
    inline gm_structs::RedisOptions readValue<gm_structs::RedisOptions>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RedisOptions obj;
        obj.username = gm::wire::codec::readOptional<std::string>(_buf);
        obj.password = gm::wire::codec::readOptional<std::string>(_buf);
        obj.db = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.connect_timeout_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.command_timeout_ms = gm::wire::codec::readOptional<std::int32_t>(_buf);
        obj.client_name = gm::wire::codec::readOptional<std::string>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RedisReply>(gm::byteio::IByteWriter& _buf, const gm_structs::RedisReply& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.request_id);
        gm::wire::codec::writeValue(_buf, obj.client);
        gm::wire::codec::writeValue(_buf, obj.ok);
        gm::wire::codec::writeValue(_buf, obj.error);
        gm::wire::codec::writeValue(_buf, obj.payload);
        gm::wire::codec::writeValue(_buf, obj.size);
    }

    template<>
    inline gm_structs::RedisReply readValue<gm_structs::RedisReply>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RedisReply obj;
        obj.request_id = gm::wire::codec::readValue<double>(_buf);
        obj.client = gm::wire::codec::readValue<double>(_buf);
        obj.ok = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::string>(_buf);
        obj.payload = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.size = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RedisMessage>(gm::byteio::IByteWriter& _buf, const gm_structs::RedisMessage& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.channel);
        gm::wire::codec::writeValue(_buf, obj.pattern);
        gm::wire::codec::writeValue(_buf, obj.text);
        gm::wire::codec::writeValue(_buf, obj.payload);
        gm::wire::codec::writeValue(_buf, obj.size);
    }

    template<>
    inline gm_structs::RedisMessage readValue<gm_structs::RedisMessage>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RedisMessage obj;
        obj.channel = gm::wire::codec::readValue<std::string>(_buf);
        obj.pattern = gm::wire::codec::readValue<std::string>(_buf);
        obj.text = gm::wire::codec::readValue<std::string>(_buf);
        obj.payload = gm::wire::codec::readValue<std::int32_t>(_buf);
        obj.size = gm::wire::codec::readValue<std::int32_t>(_buf);
        return obj;
    }

    template<>
    inline void writeValue<gm_structs::RedisPubSubStatus>(gm::byteio::IByteWriter& _buf, const gm_structs::RedisPubSubStatus& obj)
    {
        gm::wire::codec::writeValue(_buf, obj.connected);
        gm::wire::codec::writeValue(_buf, obj.error);
    }

    template<>
    inline gm_structs::RedisPubSubStatus readValue<gm_structs::RedisPubSubStatus>(gm::byteio::BufferReader& _buf)
    {
        gm_structs::RedisPubSubStatus obj;
        obj.connected = gm::wire::codec::readValue<bool>(_buf);
        obj.error = gm::wire::codec::readValue<std::string>(_buf);
        return obj;
    }

}

namespace gm::wire::details
{
    template<>
    struct gm_struct_traits<gm_structs::RedisOptions>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 0;
    };

    template<>
    struct gm_struct_traits<gm_structs::RedisReply>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 1;
    };

    template<>
    struct gm_struct_traits<gm_structs::RedisMessage>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 2;
    };

    template<>
    struct gm_struct_traits<gm_structs::RedisPubSubStatus>
    {
        static constexpr bool is_gm_struct = true;
        static constexpr std::uint32_t codec_id = 3;
    };

}

std::string redis_version();
void redis_shutdown();
std::int32_t redis_payload_read(std::int32_t payload, gm::wire::GMBuffer dest, std::int32_t offset);
bool redis_payload_free(std::int32_t payload);
std::uint64_t redis_connect(std::string_view host, std::uint32_t port);
std::uint64_t redis_connect_ex(std::string_view host, std::uint32_t port, const std::optional<gm_structs::RedisOptions>& options);
std::string redis_connect_last_error();
bool redis_disconnect(std::uint64_t client);
bool redis_is_connected(std::uint64_t client);
std::string redis_last_error(std::uint64_t client);
bool redis_set_timeout_ms(std::uint64_t client, std::uint32_t timeout_ms);
std::int32_t redis_cmd_argv_pack(std::uint64_t client, gm::wire::GMBuffer argvPack, std::uint32_t argc, gm::wire::GMBuffer outBuff, double outCap);
std::uint32_t redis_cmd_pack_len_last();
std::uint64_t redis_async_command(std::uint64_t client, gm::wire::GMBuffer argvPack, std::uint32_t argc, const gm::wire::GMFunction& on_reply);
bool redis_async_stop();
bool redis_async_is_running();
bool redis_async_start(const gm::wire::GMFunction& func_callback_done, const gm::wire::GMFunction& func_callback_error);
std::int32_t redis_async_pending();
bool redis_async_cmd_argv(std::uint64_t client, std::uint64_t request_id, gm::wire::GMBuffer argvPack, std::uint32_t argc);
std::int32_t redis_async_poll(gm::wire::GMBuffer outBuff, double outCap);
std::uint64_t redis_async_poll_request_id_last();
std::uint64_t redis_async_poll_client_id_last();
std::uint32_t redis_async_poll_payload_len_last();
bool redis_pubsub_start_ex(std::string_view host, std::uint32_t port, const std::optional<gm_structs::RedisOptions>& options, const gm::wire::GMFunction& on_message, const gm::wire::GMFunction& on_status);
bool redis_pubsub_stop();
bool redis_pubsub_is_running();
bool redis_pubsub_is_connected();
std::string redis_pubsub_last_error();
bool redis_pubsub_subscribe(std::string_view channel);
bool redis_pubsub_unsubscribe(std::string_view channel);
bool redis_pubsub_psubscribe(std::string_view pattern);
bool redis_pubsub_punsubscribe(std::string_view pattern);
bool redis_pubsub_start(std::string_view host, std::uint32_t port);
std::int32_t redis_pubsub_pending();
std::int32_t redis_pubsub_poll(gm::wire::GMBuffer outBuff, double outCap);
std::uint32_t redis_pubsub_poll_channel_len_last();
std::uint32_t redis_pubsub_poll_payload_len_last();
