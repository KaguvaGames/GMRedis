// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMRedisInternal_ios.h"
#import "native/GMRedisInternal_exports.h"
#import <objc/runtime.h>


extern "C" const char* extOptGetString(char* _ext, char* _opt);

// Adapter: matches const signature expected by the C++ API
static const char* ExtOptGetString(const char* ext, const char* opt)
{
    return extOptGetString(const_cast<char*>(ext), const_cast<char*>(opt));
}

static BOOL GMIsSubclassOf(Class cls, Class base)
{
    for (Class c = cls; c != Nil; c = class_getSuperclass(c)) {
        if (c == base) return YES;
    }
    return NO;
}

static void GMInjectSelectorsIntoSubclass(Class subclass, Class base)
{
    // Build set of methods already defined on subclass
    unsigned subCount = 0;
    Method *subList = class_copyMethodList(subclass, &subCount);

    CFMutableSetRef owned = CFSetCreateMutable(kCFAllocatorDefault, 0, NULL);
    for (unsigned i = 0; i < subCount; ++i) {
        CFSetAddValue(owned, method_getName(subList[i]));
    }

    // Walk base class methods
    unsigned baseCount = 0;
    Method *baseList = class_copyMethodList(base, &baseCount);

    for (unsigned i = 0; i < baseCount; ++i) {
        SEL sel = method_getName(baseList[i]);
        const char *name = sel_getName(sel);

        // Only inject extension selectors (methods prefixed with __EXT_NATIVE__)
        if (!name || strncmp(name, "__EXT_NATIVE__", 13) != 0) continue;

        // Add only if subclass doesn't already have it
        if (!CFSetContainsValue(owned, sel)) {
            IMP imp = method_getImplementation(baseList[i]);
            const char *types = method_getTypeEncoding(baseList[i]);
            if (class_addMethod(subclass, sel, imp, types)) {
                CFSetAddValue(owned, sel);
            }
        }
    }

    if (subList) free(subList);
    if (baseList) free(baseList);
    if (owned) CFRelease(owned);
}

@implementation GMRedisInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMRedisInternal class];

    for (int i = 0; i < num; ++i) {
        Class cls = classes[i];
        if (cls == base) continue;

        // We only care about direct or indirect subclasses
        if (GMIsSubclassOf(cls, base)) {
            GMInjectSelectorsIntoSubclass(cls, base);
        }
    }

    free(classes);

    gm::details::GMRTRunnerInterface ri{};
    ri.ExtOptGetString = &ExtOptGetString;
    GMExtensionInitialise(&ri, sizeof(ri));
}

- (char*)__EXT_NATIVE__redis_version
{
    return __EXT_NATIVE__redis_version();
}
- (double)__EXT_NATIVE__redis_shutdown
{
    return __EXT_NATIVE__redis_shutdown();
}
- (double)__EXT_NATIVE__redis_payload_read:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_payload_read(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_payload_free:(double)payload
{
    return __EXT_NATIVE__redis_payload_free(payload);
}
- (double)__EXT_NATIVE__redis_connect:(char*)host arg1:(double)port arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__redis_connect(host, port, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__redis_connect_ex:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__redis_connect_ex(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (char*)__EXT_NATIVE__redis_connect_last_error
{
    return __EXT_NATIVE__redis_connect_last_error();
}
- (double)__EXT_NATIVE__redis_disconnect:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_disconnect(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_is_connected:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_is_connected(__arg_buffer, __arg_buffer_length);
}
- (char*)__EXT_NATIVE__redis_last_error:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_last_error(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_set_timeout_ms:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_set_timeout_ms(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_cmd_argv_pack:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_cmd_argv_pack(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_cmd_pack_len_last
{
    return __EXT_NATIVE__redis_cmd_pack_len_last();
}
- (double)__EXT_NATIVE__redis_async_command:(char*)__arg_buffer arg1:(double)__arg_buffer_length arg2:(char*)__ret_buffer arg3:(double)__ret_buffer_length
{
    return __EXT_NATIVE__redis_async_command(__arg_buffer, __arg_buffer_length, __ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_stop
{
    return __EXT_NATIVE__redis_async_stop();
}
- (double)__EXT_NATIVE__redis_async_is_running
{
    return __EXT_NATIVE__redis_async_is_running();
}
- (double)__EXT_NATIVE__redis_async_start:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_async_start(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_pending
{
    return __EXT_NATIVE__redis_async_pending();
}
- (double)__EXT_NATIVE__redis_async_cmd_argv:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_async_cmd_argv(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_poll:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_async_poll(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_poll_request_id_last:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__redis_async_poll_request_id_last(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_poll_client_id_last:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__redis_async_poll_client_id_last(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__redis_async_poll_payload_len_last
{
    return __EXT_NATIVE__redis_async_poll_payload_len_last();
}
- (double)__EXT_NATIVE__redis_pubsub_start_ex:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_pubsub_start_ex(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_pubsub_stop
{
    return __EXT_NATIVE__redis_pubsub_stop();
}
- (double)__EXT_NATIVE__redis_pubsub_is_running
{
    return __EXT_NATIVE__redis_pubsub_is_running();
}
- (double)__EXT_NATIVE__redis_pubsub_is_connected
{
    return __EXT_NATIVE__redis_pubsub_is_connected();
}
- (char*)__EXT_NATIVE__redis_pubsub_last_error
{
    return __EXT_NATIVE__redis_pubsub_last_error();
}
- (double)__EXT_NATIVE__redis_pubsub_subscribe:(char*)channel
{
    return __EXT_NATIVE__redis_pubsub_subscribe(channel);
}
- (double)__EXT_NATIVE__redis_pubsub_unsubscribe:(char*)channel
{
    return __EXT_NATIVE__redis_pubsub_unsubscribe(channel);
}
- (double)__EXT_NATIVE__redis_pubsub_psubscribe:(char*)pattern
{
    return __EXT_NATIVE__redis_pubsub_psubscribe(pattern);
}
- (double)__EXT_NATIVE__redis_pubsub_punsubscribe:(char*)pattern
{
    return __EXT_NATIVE__redis_pubsub_punsubscribe(pattern);
}
- (double)__EXT_NATIVE__redis_pubsub_start:(char*)host arg1:(double)port
{
    return __EXT_NATIVE__redis_pubsub_start(host, port);
}
- (double)__EXT_NATIVE__redis_pubsub_pending
{
    return __EXT_NATIVE__redis_pubsub_pending();
}
- (double)__EXT_NATIVE__redis_pubsub_poll:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__redis_pubsub_poll(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__redis_pubsub_poll_channel_len_last
{
    return __EXT_NATIVE__redis_pubsub_poll_channel_len_last();
}
- (double)__EXT_NATIVE__redis_pubsub_poll_payload_len_last
{
    return __EXT_NATIVE__redis_pubsub_poll_payload_len_last();
}
- (double)__EXT_NATIVE__GMRedis_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRedis_invocation_handler(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__GMRedis_queue_buffer:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMRedis_queue_buffer(__arg_buffer, __arg_buffer_length);
}
@end

