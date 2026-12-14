package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMRedisBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMRedis");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMRedis_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__GMRedis_queue_buffer(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__redis_version();
    public static native double __EXT_JNI__redis_shutdown();
    public static native double __EXT_JNI__redis_payload_read(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_payload_free(double payload);
    public static native double __EXT_JNI__redis_connect(String host, double port, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__redis_connect_ex(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__redis_connect_last_error();
    public static native double __EXT_JNI__redis_disconnect(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_is_connected(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native String __EXT_JNI__redis_last_error(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_set_timeout_ms(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_cmd_argv_pack(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_cmd_pack_len_last();
    public static native double __EXT_JNI__redis_async_command(ByteBuffer __arg_buffer, double __arg_buffer_length, ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__redis_async_stop();
    public static native double __EXT_JNI__redis_async_is_running();
    public static native double __EXT_JNI__redis_async_start(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_async_pending();
    public static native double __EXT_JNI__redis_async_cmd_argv(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_async_poll(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_async_poll_request_id_last(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__redis_async_poll_client_id_last(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__redis_async_poll_payload_len_last();
    public static native double __EXT_JNI__redis_pubsub_start_ex(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_pubsub_stop();
    public static native double __EXT_JNI__redis_pubsub_is_running();
    public static native double __EXT_JNI__redis_pubsub_is_connected();
    public static native String __EXT_JNI__redis_pubsub_last_error();
    public static native double __EXT_JNI__redis_pubsub_subscribe(String channel);
    public static native double __EXT_JNI__redis_pubsub_unsubscribe(String channel);
    public static native double __EXT_JNI__redis_pubsub_psubscribe(String pattern);
    public static native double __EXT_JNI__redis_pubsub_punsubscribe(String pattern);
    public static native double __EXT_JNI__redis_pubsub_start(String host, double port);
    public static native double __EXT_JNI__redis_pubsub_pending();
    public static native double __EXT_JNI__redis_pubsub_poll(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__redis_pubsub_poll_channel_len_last();
    public static native double __EXT_JNI__redis_pubsub_poll_payload_len_last();
}