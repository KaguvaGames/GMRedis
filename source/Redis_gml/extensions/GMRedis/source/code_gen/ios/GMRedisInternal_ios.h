// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMRedisInternal : NSObject
- (char*)__EXT_NATIVE__redis_version;
- (double)__EXT_NATIVE__redis_shutdown;
- (double)__EXT_NATIVE__redis_payload_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_payload_free:(double)payload;
- (double)__EXT_NATIVE__redis_connect:(char*)host arg1:(double)port arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__redis_connect_ex:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (char*)__EXT_NATIVE__redis_connect_last_error;
- (double)__EXT_NATIVE__redis_disconnect:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_is_connected:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (char*)__EXT_NATIVE__redis_last_error:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_set_timeout_ms:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_cmd_argv_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_cmd_pack_len_last;
- (double)__EXT_NATIVE__redis_async_command:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__redis_async_stop;
- (double)__EXT_NATIVE__redis_async_is_running;
- (double)__EXT_NATIVE__redis_async_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_async_pending;
- (double)__EXT_NATIVE__redis_async_cmd_argv:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_async_poll:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_async_poll_request_id_last:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__redis_async_poll_client_id_last:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__redis_async_poll_payload_len_last;
- (double)__EXT_NATIVE__redis_pubsub_start_ex:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_pubsub_stop;
- (double)__EXT_NATIVE__redis_pubsub_is_running;
- (double)__EXT_NATIVE__redis_pubsub_is_connected;
- (char*)__EXT_NATIVE__redis_pubsub_last_error;
- (double)__EXT_NATIVE__redis_pubsub_subscribe:(char*)channel;
- (double)__EXT_NATIVE__redis_pubsub_unsubscribe:(char*)channel;
- (double)__EXT_NATIVE__redis_pubsub_psubscribe:(char*)pattern;
- (double)__EXT_NATIVE__redis_pubsub_punsubscribe:(char*)pattern;
- (double)__EXT_NATIVE__redis_pubsub_start:(char*)host arg1:(double)port;
- (double)__EXT_NATIVE__redis_pubsub_pending;
- (double)__EXT_NATIVE__redis_pubsub_poll:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__redis_pubsub_poll_channel_len_last;
- (double)__EXT_NATIVE__redis_pubsub_poll_payload_len_last;
- (double)__EXT_NATIVE__GMRedis_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__GMRedis_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
@end

