package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMRedisBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMRedisInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMRedis_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMRedis_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__GMRedis_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__GMRedis_queue_buffer(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__redis_version()
    {
        return __EXT_JNI__redis_version();
    }
    public double __EXT_NATIVE__redis_shutdown()
    {
        return __EXT_JNI__redis_shutdown();
    }
    public double __EXT_NATIVE__redis_payload_read(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_payload_read(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_payload_free(double payload)
    {
        return __EXT_JNI__redis_payload_free(payload);
    }
    public double __EXT_NATIVE__redis_connect(String host, double port, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__redis_connect(host, port, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__redis_connect_ex(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__redis_connect_ex(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__redis_connect_last_error()
    {
        return __EXT_JNI__redis_connect_last_error();
    }
    public double __EXT_NATIVE__redis_disconnect(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_disconnect(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_is_connected(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_is_connected(__arg_buffer, __arg_buffer_length);
    }
    public String __EXT_NATIVE__redis_last_error(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_last_error(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_set_timeout_ms(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_set_timeout_ms(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_cmd_argv_pack(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_cmd_argv_pack(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_cmd_pack_len_last()
    {
        return __EXT_JNI__redis_cmd_pack_len_last();
    }
    public double __EXT_NATIVE__redis_async_command(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__redis_async_command(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_stop()
    {
        return __EXT_JNI__redis_async_stop();
    }
    public double __EXT_NATIVE__redis_async_is_running()
    {
        return __EXT_JNI__redis_async_is_running();
    }
    public double __EXT_NATIVE__redis_async_start(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_async_start(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_pending()
    {
        return __EXT_JNI__redis_async_pending();
    }
    public double __EXT_NATIVE__redis_async_cmd_argv(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_async_cmd_argv(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_poll(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_async_poll(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_poll_request_id_last(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__redis_async_poll_request_id_last(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_poll_client_id_last(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__redis_async_poll_client_id_last(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__redis_async_poll_payload_len_last()
    {
        return __EXT_JNI__redis_async_poll_payload_len_last();
    }
    public double __EXT_NATIVE__redis_pubsub_start_ex(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_pubsub_start_ex(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_pubsub_stop()
    {
        return __EXT_JNI__redis_pubsub_stop();
    }
    public double __EXT_NATIVE__redis_pubsub_is_running()
    {
        return __EXT_JNI__redis_pubsub_is_running();
    }
    public double __EXT_NATIVE__redis_pubsub_is_connected()
    {
        return __EXT_JNI__redis_pubsub_is_connected();
    }
    public String __EXT_NATIVE__redis_pubsub_last_error()
    {
        return __EXT_JNI__redis_pubsub_last_error();
    }
    public double __EXT_NATIVE__redis_pubsub_subscribe(String channel)
    {
        return __EXT_JNI__redis_pubsub_subscribe(channel);
    }
    public double __EXT_NATIVE__redis_pubsub_unsubscribe(String channel)
    {
        return __EXT_JNI__redis_pubsub_unsubscribe(channel);
    }
    public double __EXT_NATIVE__redis_pubsub_psubscribe(String pattern)
    {
        return __EXT_JNI__redis_pubsub_psubscribe(pattern);
    }
    public double __EXT_NATIVE__redis_pubsub_punsubscribe(String pattern)
    {
        return __EXT_JNI__redis_pubsub_punsubscribe(pattern);
    }
    public double __EXT_NATIVE__redis_pubsub_start(String host, double port)
    {
        return __EXT_JNI__redis_pubsub_start(host, port);
    }
    public double __EXT_NATIVE__redis_pubsub_pending()
    {
        return __EXT_JNI__redis_pubsub_pending();
    }
    public double __EXT_NATIVE__redis_pubsub_poll(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__redis_pubsub_poll(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__redis_pubsub_poll_channel_len_last()
    {
        return __EXT_JNI__redis_pubsub_poll_channel_len_last();
    }
    public double __EXT_NATIVE__redis_pubsub_poll_payload_len_last()
    {
        return __EXT_JNI__redis_pubsub_poll_payload_len_last();
    }
}