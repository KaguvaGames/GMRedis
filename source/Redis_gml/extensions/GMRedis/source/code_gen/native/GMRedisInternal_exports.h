// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMRedis_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

// Internal function used for queueing buffers to native code
GMEXPORT double __EXT_NATIVE__GMRedis_queue_buffer(char* __arg_buffer, double __arg_buffer_length);

GMEXPORT char* __EXT_NATIVE__redis_version();
GMEXPORT double __EXT_NATIVE__redis_shutdown();
GMEXPORT double __EXT_NATIVE__redis_payload_read(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_payload_free(double payload);
GMEXPORT double __EXT_NATIVE__redis_connect(char* host, double port, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_connect_ex(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT char* __EXT_NATIVE__redis_connect_last_error();
GMEXPORT double __EXT_NATIVE__redis_disconnect(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_is_connected(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT char* __EXT_NATIVE__redis_last_error(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_set_timeout_ms(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_cmd_argv_pack(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_cmd_pack_len_last();
GMEXPORT double __EXT_NATIVE__redis_async_command(char* __arg_buffer, double __arg_buffer_length, char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_stop();
GMEXPORT double __EXT_NATIVE__redis_async_is_running();
GMEXPORT double __EXT_NATIVE__redis_async_start(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_pending();
GMEXPORT double __EXT_NATIVE__redis_async_cmd_argv(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_poll(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_poll_request_id_last(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_poll_client_id_last(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_async_poll_payload_len_last();
GMEXPORT double __EXT_NATIVE__redis_pubsub_start_ex(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_pubsub_stop();
GMEXPORT double __EXT_NATIVE__redis_pubsub_is_running();
GMEXPORT double __EXT_NATIVE__redis_pubsub_is_connected();
GMEXPORT char* __EXT_NATIVE__redis_pubsub_last_error();
GMEXPORT double __EXT_NATIVE__redis_pubsub_subscribe(char* channel);
GMEXPORT double __EXT_NATIVE__redis_pubsub_unsubscribe(char* channel);
GMEXPORT double __EXT_NATIVE__redis_pubsub_psubscribe(char* pattern);
GMEXPORT double __EXT_NATIVE__redis_pubsub_punsubscribe(char* pattern);
GMEXPORT double __EXT_NATIVE__redis_pubsub_start(char* host, double port);
GMEXPORT double __EXT_NATIVE__redis_pubsub_pending();
GMEXPORT double __EXT_NATIVE__redis_pubsub_poll(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__redis_pubsub_poll_channel_len_last();
GMEXPORT double __EXT_NATIVE__redis_pubsub_poll_payload_len_last();

