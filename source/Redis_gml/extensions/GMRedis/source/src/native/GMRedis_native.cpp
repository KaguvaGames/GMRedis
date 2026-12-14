// GMRedis extension: the GML API (declarations generated in code_gen/native/GMRedisInternal_native.h).
// hiredis (third_party/vendor/hiredis) does the protocol; this file adds the client registry, reconnects, the async
// worker, the pub/sub thread and the byte formats GML reads (see spec.gmidl).
#ifdef _WIN32
    #ifndef NOMINMAX
        #define NOMINMAX
    #endif
    #ifndef WIN32_LEAN_AND_MEAN
        #define WIN32_LEAN_AND_MEAN
    #endif
    #include <winsock2.h>
#else
    #include <sys/select.h>
    #include <sys/time.h>
    #include <unistd.h>
#endif

#include "GMRedis_native.h"

#include <hiredis/hiredis.h>

#include <algorithm>
#include <atomic>
#include <chrono>
#include <cmath>
#include <condition_variable>
#include <cstdint>
#include <cstring>
#include <deque>
#include <iostream>
#include <map>
#include <memory>
#include <mutex>
#include <optional>
#include <set>
#include <string>
#include <string_view>
#include <thread>
#include <unordered_map>
#include <utility>
#include <vector>

using namespace gm::wire;
using namespace gm_structs;
using namespace gm_enums;

#define REDIS_EXT_VERSION "1.1.0"
#define REDIS_STR2(x) #x
#define REDIS_STR(x) REDIS_STR2(x)

namespace
{

constexpr std::uint32_t REDIS_CONNECT_TIMEOUT_MS = 2000;
constexpr std::uint32_t REDIS_DEFAULT_TIMEOUT_MS = 5000;  // per command
constexpr std::uint32_t REDIS_RECONNECT_MIN_MS   = 500;
constexpr std::uint32_t REDIS_RECONNECT_MAX_MS   = 10000;

std::uint32_t to_u32(double v)
{
    if (!std::isfinite(v) || v < 0.0) return 0;
    if (v > 4294967295.0) return 4294967295u;
    return (std::uint32_t)v;
}

timeval ms_to_timeval(std::uint32_t ms)
{
    timeval tv;
    tv.tv_sec  = (long)(ms / 1000);
    tv.tv_usec = (long)((ms % 1000) * 1000);
    return tv;
}

std::string ctx_error_text(const redisContext* ctx, const char* fallback)
{
    return (ctx && ctx->errstr[0]) ? std::string(ctx->errstr) : std::string(fallback);
}

// ============================================================
// Connection options (RedisOptions, resolved)
// ============================================================
struct ConnOptions
{
    std::optional<std::string> username;
    std::optional<std::string> password;
    std::int32_t db = 0;
    std::uint32_t connect_timeout_ms = REDIS_CONNECT_TIMEOUT_MS;
    std::uint32_t command_timeout_ms = REDIS_DEFAULT_TIMEOUT_MS;
    std::optional<std::string> client_name;
};

bool resolve_options(const std::optional<RedisOptions>& in, ConnOptions& out, std::string& err)
{
    out = ConnOptions{};
    if (!in) return true;
    out.username = in->username;
    out.password = in->password;
    out.client_name = in->client_name;
    if (out.username && !out.password) { err = "RedisOptions: username needs a password"; return false; }
    if (in->db)
    {
        if (*in->db < 0) { err = "RedisOptions: db must be >= 0"; return false; }
        out.db = *in->db;
    }
    if (in->connect_timeout_ms && *in->connect_timeout_ms > 0) out.connect_timeout_ms = (std::uint32_t)*in->connect_timeout_ms;
    if (in->command_timeout_ms && *in->command_timeout_ms > 0) out.command_timeout_ms = (std::uint32_t)*in->command_timeout_ms;
    return true;
}

// Runs one setup command; false (and err) on an I/O error or an error reply
bool setup_command(redisContext* ctx, const std::vector<std::string>& args, std::string& err)
{
    std::vector<const char*> argv(args.size());
    std::vector<size_t> argvlen(args.size());
    for (std::size_t i = 0; i < args.size(); ++i) { argv[i] = args[i].data(); argvlen[i] = args[i].size(); }

    redisReply* r = (redisReply*)redisCommandArgv(ctx, (int)args.size(), argv.data(), argvlen.data());
    if (!r) { err = ctx_error_text(ctx, "connection lost during setup"); return false; }
    const bool ok = r->type != REDIS_REPLY_ERROR;
    if (!ok) err = args[0] + ": " + std::string(r->str ? r->str : "error", r->str ? r->len : 5);
    freeReplyObject(r);
    return ok;
}

// After every (re)connect: AUTH, SELECT, CLIENT SETNAME. `subscriber`: only AUTH (pub/sub has no db)
bool ctx_setup(redisContext* ctx, const ConnOptions& o, bool subscriber, std::string& err)
{
    redisSetTimeout(ctx, ms_to_timeval(o.command_timeout_ms));
    if (o.password)
    {
        if (o.username) { if (!setup_command(ctx, { "AUTH", *o.username, *o.password }, err)) return false; }
        else if (!setup_command(ctx, { "AUTH", *o.password }, err)) return false;
    }
    if (subscriber) return true;
    if (o.db != 0 && !setup_command(ctx, { "SELECT", std::to_string(o.db) }, err)) return false;
    if (o.client_name && !setup_command(ctx, { "CLIENT", "SETNAME", *o.client_name }, err)) return false;
    return true;
}

// Connects and runs the setup; nullptr (and err) on failure
redisContext* open_context(const std::string& host, int port, const ConnOptions& o, bool subscriber, std::string& err)
{
    redisContext* ctx = redisConnectWithTimeout(host.c_str(), port, ms_to_timeval(o.connect_timeout_ms));
    if (!ctx) { err = "out of memory"; return nullptr; }
    if (ctx->err) { err = ctx_error_text(ctx, "connect failed"); redisFree(ctx); return nullptr; }
    if (!ctx_setup(ctx, o, subscriber, err)) { redisFree(ctx); return nullptr; }
    return ctx;
}

// ============================================================
// Client registry
// ============================================================
// hiredis contexts are NOT thread-safe: every command on a client (sync from the GM thread or async from the worker
// thread) holds client->mtx. shared_ptr keeps a client alive while a command runs, even if redis_disconnect()
// removes it from the registry at the same time.
struct RedisClient
{
    std::mutex mtx;                       // guards everything below except `connected`
    redisContext* ctx = nullptr;
    ConnOptions options;
    std::uint32_t reconnect_delay_ms = 0;
    std::chrono::steady_clock::time_point next_reconnect{};
    std::string last_error;

    std::atomic<bool> connected{ false }; // readable without mtx (never blocks the GM thread)

    ~RedisClient() { if (ctx) redisFree(ctx); }
};

std::mutex g_clients_mtx;
std::unordered_map<std::uint64_t, std::shared_ptr<RedisClient>> g_clients;
std::atomic<std::uint64_t> g_next_client_id{ 1 };

std::mutex g_connect_err_mtx;
std::string g_connect_last_error;

void set_connect_error(const std::string& e)
{
    std::lock_guard<std::mutex> lock(g_connect_err_mtx);
    g_connect_last_error = e;
}

std::shared_ptr<RedisClient> find_client(std::uint64_t id)
{
    std::lock_guard<std::mutex> lock(g_clients_mtx);
    auto it = g_clients.find(id);
    return (it == g_clients.end()) ? nullptr : it->second;
}

// Caller holds c.mtx. True if the context is usable, reconnecting (with exponential backoff) when a previous command
// broke it (Redis restart, timeout...).
bool client_ensure_connected(RedisClient& c)
{
    if (!c.ctx) return false;
    if (c.ctx->err == 0) return true;

    const auto now = std::chrono::steady_clock::now();
    if (now < c.next_reconnect) return false;

    std::string err;
    if (redisReconnect(c.ctx) == REDIS_OK && c.ctx->err == 0 && ctx_setup(c.ctx, c.options, false, err))
    {
        c.reconnect_delay_ms = 0;
        c.last_error.clear();
        c.connected = true;
        std::cout << "[Redis] reconnected" << std::endl;
        return true;
    }

    c.last_error = err.empty() ? ctx_error_text(c.ctx, "reconnect failed") : err;
    if (c.ctx->err == 0) c.ctx->err = REDIS_ERR_OTHER;  // setup failed on a live socket: retry it later too
    c.reconnect_delay_ms = c.reconnect_delay_ms ? std::min(c.reconnect_delay_ms * 2, REDIS_RECONNECT_MAX_MS) : REDIS_RECONNECT_MIN_MS;
    c.next_reconnect = now + std::chrono::milliseconds(c.reconnect_delay_ms);
    std::cout << "[Redis] reconnect failed (" << c.last_error << "), retry in " << c.reconnect_delay_ms << "ms" << std::endl;
    return false;
}

// Runs one command (thread-safe). nullptr and err on failure. Failed commands are NOT retried: the command may have
// run before the connection broke (INCR, PUBLISH...). The next command reconnects.
redisReply* client_command(RedisClient& c, const std::vector<std::string>& args, std::string& err)
{
    std::lock_guard<std::mutex> lock(c.mtx);

    if (!client_ensure_connected(c))
    {
        err = c.last_error.empty() ? "Redis not connected" : c.last_error;
        return nullptr;
    }

    const std::size_t argc = args.size();
    std::vector<const char*> argv(argc);
    std::vector<size_t> argvlen(argc);
    for (std::size_t i = 0; i < argc; ++i) { argv[i] = args[i].data(); argvlen[i] = args[i].size(); }

    redisReply* reply = (redisReply*)redisCommandArgv(c.ctx, (int)argc, argv.data(), argvlen.data());
    if (!reply)
    {
        // I/O error or timeout: the context is unusable now, reconnect on the next command
        err = ctx_error_text(c.ctx, "redisCommandArgv failed");
        c.last_error = err;
        c.connected = false;
        c.next_reconnect = {};
    }
    else c.last_error.clear();
    return reply;
}

// ============================================================
// TLV encoding
// ============================================================
enum TLV : std::uint8_t
{
    TLV_NIL = 0, TLV_INT64 = 1, TLV_DOUBLE = 2, TLV_STRING = 3, TLV_ARRAY = 4, TLV_ERROR = 5, TLV_STATUS = 6, TLV_BOOL = 7
};

void append_u8(std::vector<std::uint8_t>& out, std::uint8_t v) { out.push_back(v); }

void append_u32(std::vector<std::uint8_t>& out, std::uint32_t v)
{
    for (int i = 0; i < 4; ++i) out.push_back((std::uint8_t)(v >> (8 * i)));
}

void append_u64(std::vector<std::uint8_t>& out, std::uint64_t v)
{
    for (int i = 0; i < 8; ++i) out.push_back((std::uint8_t)(v >> (8 * i)));
}

void append_f64(std::vector<std::uint8_t>& out, double d)
{
    static_assert(sizeof(double) == 8, "double must be 8 bytes");
    std::uint64_t bits;
    std::memcpy(&bits, &d, 8);
    append_u64(out, bits);
}

void append_bytes(std::vector<std::uint8_t>& out, const char* p, std::size_t n)
{
    if (p && n) out.insert(out.end(), (const std::uint8_t*)p, (const std::uint8_t*)p + n);
}

void append_str(std::vector<std::uint8_t>& out, std::uint8_t type, const char* p, std::size_t n)
{
    append_u8(out, type);
    append_u32(out, (std::uint32_t)n);
    append_bytes(out, p, n);
}

void pack_reply(std::vector<std::uint8_t>& out, const redisReply* r, int depth = 0)
{
    if (!r || depth > 64) { append_u8(out, TLV_NIL); return; }

    switch (r->type)
    {
    case REDIS_REPLY_INTEGER:
        append_u8(out, TLV_INT64);
        append_u64(out, (std::uint64_t)(std::int64_t)r->integer);
        break;
    case REDIS_REPLY_DOUBLE:
        append_u8(out, TLV_DOUBLE);
        append_f64(out, r->dval);
        break;
    case REDIS_REPLY_BOOL:
        append_u8(out, TLV_BOOL);
        append_u8(out, (std::uint8_t)(r->integer ? 1 : 0));
        break;
    case REDIS_REPLY_STRING:
    case REDIS_REPLY_VERB:
    case REDIS_REPLY_BIGNUM:
        append_str(out, TLV_STRING, r->str, r->len);
        break;
    case REDIS_REPLY_STATUS:
        append_str(out, TLV_STATUS, r->str, r->len);
        break;
    case REDIS_REPLY_ERROR:
        append_str(out, TLV_ERROR, r->str, r->len);
        break;
    case REDIS_REPLY_ARRAY:
    case REDIS_REPLY_SET:
    case REDIS_REPLY_PUSH:
    case REDIS_REPLY_MAP:  // hiredis stores a map as k,v,k,v... in element[] (elements counts them all)
        append_u8(out, TLV_ARRAY);
        append_u32(out, (std::uint32_t)r->elements);
        for (size_t i = 0; i < r->elements; ++i) pack_reply(out, r->element[i], depth + 1);
        break;
    default:  // NIL and anything unknown
        append_u8(out, TLV_NIL);
        break;
    }
}

// ============================================================
// GameMaker buffers
// ============================================================
// argvPack: [u32 len][bytes...] x argc. False if the buffer is shorter than it claims.
bool decode_argv_pack(GMBuffer& argvPack, std::uint32_t argc, std::vector<std::string>& out_args)
{
    out_args.clear();
    const auto* p = (const std::uint8_t*)argvPack.data();
    const std::uint64_t n = argvPack.length();
    if (!p || argc > 1000000) return false;

    out_args.reserve(argc);
    std::uint64_t pos = 0;
    for (std::uint32_t i = 0; i < argc; ++i)
    {
        if (pos + 4 > n) return false;
        const std::uint32_t len = (std::uint32_t)p[pos] | ((std::uint32_t)p[pos + 1] << 8) | ((std::uint32_t)p[pos + 2] << 16) | ((std::uint32_t)p[pos + 3] << 24);
        pos += 4;
        if (pos + len > n) return false;
        out_args.emplace_back((const char*)p + pos, (std::size_t)len);
        pos += len;
    }
    return true;
}

std::uint64_t buffer_cap(GMBuffer& b, double outCap) { return std::min<std::uint64_t>(to_u32(outCap), b.length()); }

// Copies `bytes` to the start of outBuff. The usable size is the smaller of outCap and the buffer's real size.
// Returns the size written, or -(required) if it doesn't fit.
std::int32_t write_out(GMBuffer& outBuff, double outCap, const std::vector<std::uint8_t>& bytes)
{
    if (bytes.size() > buffer_cap(outBuff, outCap) || !outBuff.data()) return -(std::int32_t)bytes.size();
    if (!bytes.empty()) std::memcpy(outBuff.data(), bytes.data(), bytes.size());
    return (std::int32_t)bytes.size();
}

std::uint32_t g_last_pack_len = 0;

// ============================================================
// Callbacks and payloads
// ============================================================
// true while redis_shutdown runs: no callback reaches GML any more
std::atomic<bool> g_silent{ false };

template <class T>
void notify(const GMFunction& fn, const T& event)
{
    if (fn && !g_silent.load()) fn.call(event);
}

// Binary data a callback can't carry, kept until redis_payload_read / redis_payload_free (or 60 s)
constexpr auto REDIS_PAYLOAD_KEEP = std::chrono::seconds(60);
struct Payload
{
    std::vector<std::uint8_t> bytes;
    std::chrono::steady_clock::time_point created;
};
std::mutex g_payload_mtx;
std::map<std::int32_t, Payload> g_payloads;  // ordered by id = by age
std::int32_t g_payload_next = 0;

std::int32_t payload_store(std::vector<std::uint8_t>&& bytes)
{
    const auto now = std::chrono::steady_clock::now();
    std::lock_guard<std::mutex> lock(g_payload_mtx);
    // Drop the ones nobody read (the oldest come first)
    while (!g_payloads.empty() && now - g_payloads.begin()->second.created > REDIS_PAYLOAD_KEEP) g_payloads.erase(g_payloads.begin());
    if (g_payload_next >= 0x7FFFFFF0) g_payload_next = 0;
    const std::int32_t id = ++g_payload_next;
    g_payloads[id] = Payload{ std::move(bytes), now };
    return id;
}

// ============================================================
// Async engine
// ============================================================
struct AsyncReq
{
    std::uint64_t client_id = 0;
    std::uint64_t request_id = 0;
    std::vector<std::string> args;  // binary-safe argv
    GMFunction on_reply = nullptr;  // redis_async_command; null for redis_async_cmd_argv (polled)
};

struct AsyncDone
{
    std::uint64_t request_id = 0;
    std::uint64_t client_id = 0;
    bool ok = false;
    std::vector<std::uint8_t> payload;  // TLV reply if ok, else error bytes (utf8)
};

std::atomic<bool> g_async_running{ false };
bool g_async_stop = false;  // guarded by g_async_in_mtx
std::thread g_async_thread;

std::mutex g_async_in_mtx;
std::condition_variable g_async_in_cv;  // wakes the worker (no busy polling)
std::deque<AsyncReq> g_async_in;

std::mutex g_async_out_mtx;
std::deque<AsyncDone> g_async_out;

std::mutex g_async_cb_mtx;
GMFunction g_cb_done = nullptr;
GMFunction g_cb_error = nullptr;

std::uint64_t g_last_async_reqid = 0;
std::uint64_t g_last_async_client = 0;
std::uint32_t g_last_async_payload_len = 0;
std::atomic<std::uint64_t> g_async_next_id{ 0 };  // ids of redis_async_command

void async_push_done(AsyncDone&& d, const GMFunction& on_reply)
{
    if (on_reply)
    {
        RedisReply ev{};
        ev.request_id = (double)d.request_id;
        ev.client = (double)d.client_id;
        ev.ok = d.ok;
        if (d.ok)
        {
            ev.size = (std::int32_t)d.payload.size();
            ev.payload = payload_store(std::move(d.payload));
        }
        else
            ev.error.assign(d.payload.begin(), d.payload.end());
        notify(on_reply, ev);
        return;
    }

    const std::uint64_t rid = d.request_id;
    const std::uint64_t cid = d.client_id;
    const bool ok = d.ok;
    {
        std::lock_guard<std::mutex> lock(g_async_out_mtx);
        g_async_out.push_back(std::move(d));
    }

    // Callbacks are only signals (the record is taken with redis_async_poll). Copy under the lock, call outside.
    GMFunction cb;
    {
        std::lock_guard<std::mutex> lock(g_async_cb_mtx);
        cb = ok ? g_cb_done : g_cb_error;
    }
    if (cb && !g_silent.load()) cb.call((double)(ok ? rid : cid));
}

void async_push_error(const AsyncReq& req, const std::string& err)
{
    AsyncDone d;
    d.request_id = req.request_id;
    d.client_id = req.client_id;
    d.payload.assign(err.begin(), err.end());
    async_push_done(std::move(d), req.on_reply);
}

void async_thread_main()
{
    // One worker: commands run in order (each client is one Redis connection anyway, see client->mtx)
    while (true)
    {
        AsyncReq req;
        {
            std::unique_lock<std::mutex> lock(g_async_in_mtx);
            g_async_in_cv.wait(lock, [] { return g_async_stop || !g_async_in.empty(); });
            if (g_async_stop) break;
            req = std::move(g_async_in.front());
            g_async_in.pop_front();
        }

        auto c = find_client(req.client_id);
        std::string err = "Invalid client";
        redisReply* reply = c ? client_command(*c, req.args, err) : nullptr;
        if (!reply) { async_push_error(req, err); continue; }

        AsyncDone done;
        done.request_id = req.request_id;
        done.client_id = req.client_id;
        done.ok = true;
        done.payload.reserve(256);
        pack_reply(done.payload, reply);
        freeReplyObject(reply);
        async_push_done(std::move(done), req.on_reply);
    }
}

// ============================================================
// PubSub (continuous subscriber)
// ============================================================
// The pubsub thread owns g_pubsub_ctx. GML only queues subscribe/unsubscribe commands and polls received messages.
// If Redis drops, the thread reconnects (with backoff) and subscribes again to every channel and pattern.
// Messages published while disconnected are lost (Redis PubSub has no history).
enum class SubCmd { Subscribe = 0, Unsubscribe = 1, PSubscribe = 2, PUnsubscribe = 3 };

redisContext* g_pubsub_ctx = nullptr;
std::string g_pubsub_host;
int g_pubsub_port = 0;
ConnOptions g_pubsub_options;

std::atomic<bool> g_pubsub_running{ false };
std::atomic<bool> g_pubsub_stop{ false };
std::atomic<bool> g_pubsub_connected{ false };
std::thread g_pubsub_thread;

std::mutex g_pubsub_err_mtx;
std::string g_pubsub_last_error;

struct PubSubMsg
{
    std::string channel;
    std::string payload;
};

std::mutex g_pubsub_out_mtx;
std::deque<PubSubMsg> g_pubsub_out;  // redis_pubsub_start (polled)

// redis_pubsub_start_ex: callbacks instead of the queue (set before the thread starts)
GMFunction g_pubsub_on_message = nullptr;
GMFunction g_pubsub_on_status = nullptr;
bool g_pubsub_reported = false;  // the connection state on_status last reported (pubsub thread)

void pubsub_report(bool connected, const std::string& err)
{
    if (!g_pubsub_on_status || connected == g_pubsub_reported) return;
    g_pubsub_reported = connected;
    RedisPubSubStatus ev{};
    ev.connected = connected;
    if (!connected) ev.error = err;
    notify(g_pubsub_on_status, ev);
}

// Ordered queue: an unsubscribe followed by a subscribe of the same channel must end subscribed.
std::mutex g_pubsub_cmd_mtx;
std::deque<std::pair<SubCmd, std::string>> g_pubsub_cmds;

// What we want to be subscribed to (pubsub thread only), used to subscribe again after a reconnect
std::set<std::string> g_pubsub_channels;
std::set<std::string> g_pubsub_patterns;

std::uint32_t g_last_pubsub_channel_len = 0;
std::uint32_t g_last_pubsub_payload_len = 0;

void pubsub_set_error(const std::string& err)
{
    {
        std::lock_guard<std::mutex> lock(g_pubsub_err_mtx);
        g_pubsub_last_error = err;
    }
    std::cout << "[Redis PubSub] " << err << std::endl;
    pubsub_report(false, err);
}

bool pubsub_socket_readable(redisContext* ctx, long timeout_us)
{
    if (!ctx) return false;
    fd_set readfds;
    FD_ZERO(&readfds);
    timeval tv;
    tv.tv_sec = 0;
    tv.tv_usec = timeout_us;
#ifdef _WIN32
    SOCKET fd = (SOCKET)ctx->fd;
    if (fd == INVALID_SOCKET) return false;
    FD_SET(fd, &readfds);
    return select(0, &readfds, nullptr, nullptr, &tv) > 0;
#else
    int fd = (int)ctx->fd;
    if (fd < 0) return false;
    FD_SET(fd, &readfds);
    return select(fd + 1, &readfds, nullptr, nullptr, &tv) > 0;
#endif
}

// Only queues the command in hiredis' output buffer. The replies (["subscribe", ch, n]) are read by the main loop like
// any other message, so a "message" can't be swallowed while waiting for a SUBSCRIBE reply.
void pubsub_append(SubCmd cmd, const std::string& name)
{
    static const char* const fmt[] = { "SUBSCRIBE %b", "UNSUBSCRIBE %b", "PSUBSCRIBE %b", "PUNSUBSCRIBE %b" };
    redisAppendCommand(g_pubsub_ctx, fmt[(int)cmd], name.data(), name.size());
}

bool pubsub_flush()
{
    int done = 0;
    while (!done)
    {
        if (redisBufferWrite(g_pubsub_ctx, &done) == REDIS_ERR)
        {
            pubsub_set_error(ctx_error_text(g_pubsub_ctx, "PubSub write failed"));
            g_pubsub_connected = false;
            return false;
        }
    }
    return true;
}

bool pubsub_ctx_ok() { return g_pubsub_ctx && g_pubsub_ctx->err == 0; }

// Applies queued commands to the wanted sets, and sends them if connected.
void pubsub_process_commands()
{
    std::deque<std::pair<SubCmd, std::string>> cmds;
    {
        std::lock_guard<std::mutex> lock(g_pubsub_cmd_mtx);
        cmds.swap(g_pubsub_cmds);
    }
    if (cmds.empty()) return;

    const bool connected = pubsub_ctx_ok();
    for (auto& entry : cmds)
    {
        const SubCmd cmd = entry.first;
        const std::string& name = entry.second;
        bool changed = false;
        switch (cmd)
        {
        case SubCmd::Subscribe:    changed = g_pubsub_channels.insert(name).second; break;
        case SubCmd::Unsubscribe:  changed = g_pubsub_channels.erase(name) > 0; break;
        case SubCmd::PSubscribe:   changed = g_pubsub_patterns.insert(name).second; break;
        case SubCmd::PUnsubscribe: changed = g_pubsub_patterns.erase(name) > 0; break;
        }
        if (changed && connected) pubsub_append(cmd, name);
    }
    if (connected) pubsub_flush();
}

// (Re)connects, authenticates and subscribes to every wanted channel and pattern.
bool pubsub_connect()
{
    if (g_pubsub_ctx) { redisFree(g_pubsub_ctx); g_pubsub_ctx = nullptr; }
    g_pubsub_connected = false;

    std::string err;
    g_pubsub_ctx = open_context(g_pubsub_host, g_pubsub_port, g_pubsub_options, true, err);
    if (!g_pubsub_ctx) { pubsub_set_error("PubSub connect failed: " + err); return false; }

    for (const auto& ch : g_pubsub_channels) pubsub_append(SubCmd::Subscribe, ch);
    for (const auto& p : g_pubsub_patterns) pubsub_append(SubCmd::PSubscribe, p);
    if (!(g_pubsub_channels.empty() && g_pubsub_patterns.empty()) && !pubsub_flush()) return false;

    g_pubsub_connected = true;
    pubsub_report(true, "");
    return true;
}

bool reply_str_is(const redisReply* r, const char* s)
{
    return r && r->str && (r->type == REDIS_REPLY_STRING || r->type == REDIS_REPLY_STATUS) && r->len == std::strlen(s) && std::memcmp(r->str, s, r->len) == 0;
}

void pubsub_handle_reply(redisReply* reply)
{
    // ["message", channel, payload] or ["pmessage", pattern, channel, payload]
    // Control replies (["subscribe", ch, n]...) are ignored.
    const bool arr = reply->type == REDIS_REPLY_ARRAY || reply->type == REDIS_REPLY_PUSH;
    const redisReply* ch = nullptr;
    const redisReply* pattern = nullptr;
    const redisReply* payload = nullptr;
    if (arr && reply->elements == 3 && reply_str_is(reply->element[0], "message")) { ch = reply->element[1]; payload = reply->element[2]; }
    else if (arr && reply->elements == 4 && reply_str_is(reply->element[0], "pmessage")) { pattern = reply->element[1]; ch = reply->element[2]; payload = reply->element[3]; }

    if (ch && payload && ch->str && payload->type == REDIS_REPLY_STRING)
    {
        const char* data = payload->str ? payload->str : "";
        const std::size_t len = payload->str ? payload->len : 0;
        if (g_pubsub_on_message)
        {
            RedisMessage ev{};
            ev.channel.assign(ch->str, ch->len);
            if (pattern && pattern->str) ev.pattern.assign(pattern->str, pattern->len);
            ev.size = (std::int32_t)len;
            if (std::memchr(data, 0, len))
                ev.payload = payload_store(std::vector<std::uint8_t>(data, data + len));
            else
                ev.text.assign(data, len);
            notify(g_pubsub_on_message, ev);
        }
        else
        {
            std::lock_guard<std::mutex> lock(g_pubsub_out_mtx);
            g_pubsub_out.push_back({ std::string(ch->str, ch->len), std::string(data, len) });
        }
    }
    freeReplyObject(reply);
}

void pubsub_thread_main()
{
    std::uint32_t reconnect_delay_ms = 0;
    auto next_reconnect = std::chrono::steady_clock::now();

    while (!g_pubsub_stop)
    {
        pubsub_process_commands();

        if (!pubsub_ctx_ok())
        {
            g_pubsub_connected = false;
            const auto now = std::chrono::steady_clock::now();
            if (now >= next_reconnect)
            {
                if (pubsub_connect())
                {
                    reconnect_delay_ms = 0;
                    std::cout << "[Redis PubSub] connected, " << g_pubsub_channels.size() << " channels, " << g_pubsub_patterns.size() << " patterns" << std::endl;
                    continue;
                }
                reconnect_delay_ms = reconnect_delay_ms ? std::min(reconnect_delay_ms * 2, REDIS_RECONNECT_MAX_MS) : REDIS_RECONNECT_MIN_MS;
                next_reconnect = now + std::chrono::milliseconds(reconnect_delay_ms);
            }
            std::this_thread::sleep_for(std::chrono::milliseconds(50));
            continue;
        }

        // Waits up to 1 ms, so subscribe/unsubscribe commands from GML go out quickly.
        // Don't call redisGetReply() unless data is available: it would block.
        if (!pubsub_socket_readable(g_pubsub_ctx, 1000)) continue;

        redisReply* reply = nullptr;
        if (redisGetReply(g_pubsub_ctx, (void**)&reply) != REDIS_OK || !reply)
        {
            // ctx->err is set now: reconnect on the next loop
            pubsub_set_error(ctx_error_text(g_pubsub_ctx, "PubSub redisGetReply failed"));
            g_pubsub_connected = false;
            continue;
        }
        pubsub_handle_reply(reply);

        // One socket read can bring several replies: take the ones already buffered, select() won't report them.
        reply = nullptr;
        while (redisGetReplyFromReader(g_pubsub_ctx, (void**)&reply) == REDIS_OK && reply)
        {
            pubsub_handle_reply(reply);
            reply = nullptr;
        }
    }
}

bool pubsub_queue(SubCmd cmd, std::string_view name)
{
    if (!g_pubsub_running || name.empty()) return false;
    std::lock_guard<std::mutex> lock(g_pubsub_cmd_mtx);
    g_pubsub_cmds.emplace_back(cmd, std::string(name));
    return true;
}

}  // namespace

// ============================================================
// Extension
// ============================================================
std::string redis_version()
{
    return "GMRedis " REDIS_EXT_VERSION " (hiredis " REDIS_STR(HIREDIS_MAJOR) "." REDIS_STR(HIREDIS_MINOR) "." REDIS_STR(HIREDIS_PATCH) ")";
}

void redis_shutdown()
{
    g_silent = true;
    redis_async_stop();
    redis_pubsub_stop();
    {
        std::lock_guard<std::mutex> lock(g_payload_mtx);
        g_payloads.clear();
    }
    std::unordered_map<std::uint64_t, std::shared_ptr<RedisClient>> clients;
    {
        std::lock_guard<std::mutex> lock(g_clients_mtx);
        clients.swap(g_clients);
    }
    if (!clients.empty()) std::cout << "[Redis] shutdown closed " << clients.size() << " client(s)" << std::endl;
    g_silent = false;
}

// ============================================================
// Client lifecycle
// ============================================================
std::uint64_t redis_connect_ex(std::string_view host, std::uint32_t port, const std::optional<RedisOptions>& options)
{
    ConnOptions o;
    std::string err;
    if (!resolve_options(options, o, err)) { set_connect_error(err); return 0; }
    if (host.empty() || port == 0 || port > 65535) { set_connect_error("invalid host or port"); return 0; }

    redisContext* ctx = open_context(std::string(host), (int)port, o, false, err);
    if (!ctx) { set_connect_error(err); return 0; }

    auto client = std::make_shared<RedisClient>();
    client->ctx = ctx;
    client->options = std::move(o);
    client->connected = true;

    const std::uint64_t id = g_next_client_id.fetch_add(1, std::memory_order_relaxed);
    {
        std::lock_guard<std::mutex> lock(g_clients_mtx);
        g_clients[id] = std::move(client);
    }
    set_connect_error("");
    return id;
}

std::uint64_t redis_connect(std::string_view host, std::uint32_t port)
{
    return redis_connect_ex(host, port, std::nullopt);
}

std::string redis_connect_last_error()
{
    std::lock_guard<std::mutex> lock(g_connect_err_mtx);
    return g_connect_last_error;
}

bool redis_disconnect(std::uint64_t client)
{
    std::shared_ptr<RedisClient> keep;  // released after the registry lock (it may wait for a running command)
    std::lock_guard<std::mutex> lock(g_clients_mtx);
    auto it = g_clients.find(client);
    if (it == g_clients.end()) return false;
    keep = std::move(it->second);
    g_clients.erase(it);
    return true;
}

bool redis_is_connected(std::uint64_t client)
{
    auto c = find_client(client);
    return c && c->connected;
}

std::string redis_last_error(std::uint64_t client)
{
    auto c = find_client(client);
    if (!c) return "Invalid client";
    std::lock_guard<std::mutex> lock(c->mtx);
    return c->last_error;
}

bool redis_set_timeout_ms(std::uint64_t client, std::uint32_t timeout_ms)
{
    auto c = find_client(client);
    if (!c || timeout_ms == 0) return false;

    std::lock_guard<std::mutex> lock(c->mtx);
    c->options.command_timeout_ms = timeout_ms;
    if (!c->ctx || c->ctx->err) return true;  // applied on reconnect
    return redisSetTimeout(c->ctx, ms_to_timeval(timeout_ms)) == REDIS_OK;
}

// ============================================================
// Sync commands
// ============================================================
std::int32_t redis_cmd_argv_pack(std::uint64_t client, GMBuffer argvPack, std::uint32_t argc, GMBuffer outBuff, double outCap)
{
    g_last_pack_len = 0;
    if (to_u32(outCap) == 0 || argc == 0) return 0;

    auto c = find_client(client);
    if (!c) return -1;

    std::vector<std::string> args;
    if (!decode_argv_pack(argvPack, argc, args))
    {
        std::lock_guard<std::mutex> lock(c->mtx);
        c->last_error = "argvPack is shorter than argc arguments";
        return -1;
    }

    std::string err;
    redisReply* reply = client_command(*c, args, err);
    if (!reply) return -1;

    std::vector<std::uint8_t> packed;
    packed.reserve(256);
    pack_reply(packed, reply);
    freeReplyObject(reply);

    g_last_pack_len = (std::uint32_t)packed.size();
    const std::int32_t r = write_out(outBuff, outCap, packed);
    return (r == -1) ? -2 : r;  // a 1-byte reply that doesn't fit must not look like an error
}

std::uint32_t redis_cmd_pack_len_last() { return g_last_pack_len; }

// ============================================================
// Async API
// ============================================================
namespace
{
void async_start_worker()
{
    if (g_async_running.exchange(true)) return;
    if (g_async_thread.joinable()) g_async_thread.join();
    {
        std::lock_guard<std::mutex> lock(g_async_in_mtx);
        g_async_stop = false;
        g_async_in.clear();
    }
    g_async_thread = std::thread(async_thread_main);
}

bool async_queue(AsyncReq&& req)
{
    {
        std::lock_guard<std::mutex> lock(g_async_in_mtx);
        if (g_async_stop) return false;
        g_async_in.push_back(std::move(req));
    }
    g_async_in_cv.notify_one();
    return true;
}
}  // namespace

std::uint64_t redis_async_command(std::uint64_t client, GMBuffer argvPack, std::uint32_t argc, const GMFunction& on_reply)
{
    if (client == 0 || argc == 0 || !on_reply) return 0;
    AsyncReq req;
    req.client_id = client;
    if (!decode_argv_pack(argvPack, argc, req.args)) return 0;
    req.on_reply = on_reply;
    req.request_id = ++g_async_next_id;
    const std::uint64_t id = req.request_id;
    async_start_worker();
    return async_queue(std::move(req)) ? id : 0;
}

bool redis_async_start(const GMFunction& func_callback_done, const GMFunction& func_callback_error)
{
    // Never replace the callbacks of a running engine. Started by redis_async_command (no callbacks yet): take them
    {
        std::lock_guard<std::mutex> lock(g_async_cb_mtx);
        if (g_async_running && (g_cb_done || g_cb_error)) return false;
        g_cb_done = func_callback_done;
        g_cb_error = func_callback_error;
    }
    if (!g_async_running)
    {
        std::lock_guard<std::mutex> lock(g_async_out_mtx);
        g_async_out.clear();
    }
    async_start_worker();
    return true;
}

bool redis_async_stop()
{
    if (!g_async_running) return true;

    {
        std::lock_guard<std::mutex> lock(g_async_in_mtx);
        g_async_stop = true;
    }
    g_async_in_cv.notify_all();
    if (g_async_thread.joinable()) g_async_thread.join();

    // Every request gets its reply: the ones that never ran complete as errors
    std::deque<AsyncReq> left;
    {
        std::lock_guard<std::mutex> lock(g_async_in_mtx);
        left.swap(g_async_in);
    }
    for (auto& r : left) async_push_error(r, "async stopped");

    {
        std::lock_guard<std::mutex> lock(g_async_cb_mtx);
        g_cb_done = nullptr;
        g_cb_error = nullptr;
    }
    g_async_running = false;
    return true;
}

bool redis_async_is_running() { return g_async_running; }

std::int32_t redis_async_pending()
{
    std::lock_guard<std::mutex> lock(g_async_out_mtx);
    return (std::int32_t)g_async_out.size();
}

bool redis_async_cmd_argv(std::uint64_t client, std::uint64_t request_id, GMBuffer argvPack, std::uint32_t argc)
{
    if (!g_async_running) return false;
    if (client == 0 || request_id == 0 || argc == 0) return false;

    AsyncReq req;
    req.client_id = client;
    req.request_id = request_id;
    if (!decode_argv_pack(argvPack, argc, req.args)) return false;
    return async_queue(std::move(req));
}

std::int32_t redis_async_poll(GMBuffer outBuff, double outCap)
{
    const std::uint64_t cap = buffer_cap(outBuff, outCap);
    if (cap == 0) return 0;

    AsyncDone item;
    {
        std::lock_guard<std::mutex> lock(g_async_out_mtx);
        if (g_async_out.empty()) return 0;

        const auto& front = g_async_out.front();
        const std::uint32_t payload_len = (std::uint32_t)front.payload.size();
        const std::uint32_t need = 8 + 8 + 1 + 4 + payload_len;

        g_last_async_reqid = front.request_id;
        g_last_async_client = front.client_id;
        g_last_async_payload_len = payload_len;

        if (need > cap) return -(std::int32_t)need;  // stays queued: grow the buffer and poll again

        item = std::move(g_async_out.front());
        g_async_out.pop_front();
    }

    std::vector<std::uint8_t> rec;
    rec.reserve(8 + 8 + 1 + 4 + item.payload.size());
    append_u64(rec, item.request_id);
    append_u64(rec, item.client_id);
    append_u8(rec, item.ok ? 1 : 0);
    append_u32(rec, (std::uint32_t)item.payload.size());
    rec.insert(rec.end(), item.payload.begin(), item.payload.end());
    return write_out(outBuff, outCap, rec);
}

std::uint64_t redis_async_poll_request_id_last() { return g_last_async_reqid; }
std::uint64_t redis_async_poll_client_id_last() { return g_last_async_client; }
std::uint32_t redis_async_poll_payload_len_last() { return g_last_async_payload_len; }

// ============================================================
// Payloads
// ============================================================
std::int32_t redis_payload_read(std::int32_t payload, GMBuffer dest, std::int32_t offset)
{
    std::lock_guard<std::mutex> lock(g_payload_mtx);
    auto it = g_payloads.find(payload);
    if (it == g_payloads.end()) return -1;
    const auto& bytes = it->second.bytes;
    const std::int32_t size = (std::int32_t)bytes.size();
    if (!dest.data() || offset < 0 || (std::uint64_t)offset + bytes.size() > dest.length()) return size > 1 ? -size : -2;
    if (!bytes.empty()) std::memcpy((std::uint8_t*)dest.data() + offset, bytes.data(), bytes.size());
    g_payloads.erase(it);
    return size;
}

bool redis_payload_free(std::int32_t payload)
{
    std::lock_guard<std::mutex> lock(g_payload_mtx);
    return g_payloads.erase(payload) > 0;
}

// ============================================================
// PubSub API
// ============================================================
namespace
{
bool pubsub_start(std::string_view host, std::uint32_t port, const std::optional<RedisOptions>& options, const GMFunction& on_message, const GMFunction& on_status)
{
    if (g_pubsub_running) return false;
    if (g_pubsub_thread.joinable()) g_pubsub_thread.join();
    g_pubsub_on_message = on_message;
    g_pubsub_on_status = on_status;
    g_pubsub_reported = false;

    {
        std::lock_guard<std::mutex> lock(g_pubsub_err_mtx);
        g_pubsub_last_error.clear();
    }
    auto fail = [](const std::string& e) {
        if (!e.empty()) pubsub_set_error(e);
        g_pubsub_on_message = nullptr;
        g_pubsub_on_status = nullptr;
        return false;
    };
    std::string err;
    if (!resolve_options(options, g_pubsub_options, err)) return fail(err);
    if (host.empty() || port == 0 || port > 65535) return fail("invalid host or port");

    g_pubsub_host = std::string(host);
    g_pubsub_port = (int)port;
    g_pubsub_channels.clear();
    g_pubsub_patterns.clear();
    {
        std::lock_guard<std::mutex> lock(g_pubsub_out_mtx);
        g_pubsub_out.clear();
    }
    {
        std::lock_guard<std::mutex> lock(g_pubsub_cmd_mtx);
        g_pubsub_cmds.clear();
    }

    // The first connection is synchronous so the caller knows if Redis is reachable
    if (!pubsub_connect()) return fail("");

    g_pubsub_stop = false;
    g_pubsub_running = true;
    g_pubsub_thread = std::thread(pubsub_thread_main);
    return true;
}
}  // namespace

bool redis_pubsub_start_ex(std::string_view host, std::uint32_t port, const std::optional<RedisOptions>& options, const GMFunction& on_message, const GMFunction& on_status)
{
    if (!on_message) return false;
    return pubsub_start(host, port, options, on_message, on_status);
}

bool redis_pubsub_start(std::string_view host, std::uint32_t port)
{
    return pubsub_start(host, port, std::nullopt, nullptr, nullptr);
}

bool redis_pubsub_stop()
{
    if (!g_pubsub_running) return true;

    g_pubsub_stop = true;
    if (g_pubsub_thread.joinable()) g_pubsub_thread.join();
    if (g_pubsub_ctx) { redisFree(g_pubsub_ctx); g_pubsub_ctx = nullptr; }
    g_pubsub_connected = false;
    g_pubsub_on_message = nullptr;
    g_pubsub_on_status = nullptr;
    g_pubsub_running = false;
    return true;
}

bool redis_pubsub_is_running() { return g_pubsub_running; }
bool redis_pubsub_is_connected() { return g_pubsub_running && g_pubsub_connected; }

std::string redis_pubsub_last_error()
{
    std::lock_guard<std::mutex> lock(g_pubsub_err_mtx);
    return g_pubsub_last_error;
}

bool redis_pubsub_subscribe(std::string_view channel) { return pubsub_queue(SubCmd::Subscribe, channel); }
bool redis_pubsub_unsubscribe(std::string_view channel) { return pubsub_queue(SubCmd::Unsubscribe, channel); }
bool redis_pubsub_psubscribe(std::string_view pattern) { return pubsub_queue(SubCmd::PSubscribe, pattern); }
bool redis_pubsub_punsubscribe(std::string_view pattern) { return pubsub_queue(SubCmd::PUnsubscribe, pattern); }

std::int32_t redis_pubsub_pending()
{
    std::lock_guard<std::mutex> lock(g_pubsub_out_mtx);
    return (std::int32_t)g_pubsub_out.size();
}

std::int32_t redis_pubsub_poll(GMBuffer outBuff, double outCap)
{
    const std::uint64_t cap = buffer_cap(outBuff, outCap);
    if (cap == 0) return 0;

    PubSubMsg msg;
    {
        std::lock_guard<std::mutex> lock(g_pubsub_out_mtx);
        if (g_pubsub_out.empty()) return 0;

        const auto& front = g_pubsub_out.front();
        const std::uint32_t need = 4 + (std::uint32_t)front.channel.size() + 4 + (std::uint32_t)front.payload.size();
        if (need > cap) return -(std::int32_t)need;  // stays queued

        msg = std::move(g_pubsub_out.front());
        g_pubsub_out.pop_front();
    }

    g_last_pubsub_channel_len = (std::uint32_t)msg.channel.size();
    g_last_pubsub_payload_len = (std::uint32_t)msg.payload.size();

    std::vector<std::uint8_t> rec;
    rec.reserve(8 + msg.channel.size() + msg.payload.size());
    append_u32(rec, g_last_pubsub_channel_len);
    append_bytes(rec, msg.channel.data(), msg.channel.size());
    append_u32(rec, g_last_pubsub_payload_len);
    append_bytes(rec, msg.payload.data(), msg.payload.size());
    return write_out(outBuff, outCap, rec);
}

std::uint32_t redis_pubsub_poll_channel_len_last() { return g_last_pubsub_channel_len; }
std::uint32_t redis_pubsub_poll_payload_len_last() { return g_last_pubsub_payload_len; }
