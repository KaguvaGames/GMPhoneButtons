// ##### extgen :: Auto-generated file do not edit!! #####

#import "GMPhoneButtonsInternal_ios.h"
#import "native/GMPhoneButtonsInternal_exports.h"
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

@implementation GMPhoneButtonsInternal

+ (void)load
{
    // Find all loaded classes
    int num = objc_getClassList(NULL, 0);
    if (num <= 0) return;

    Class *classes = (Class *)malloc(sizeof(Class) * (unsigned)num);
    num = objc_getClassList(classes, num);

    Class base = [GMPhoneButtonsInternal class];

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

- (char*)__EXT_NATIVE__phone_buttons_get_version
{
    return __EXT_NATIVE__phone_buttons_get_version();
}
- (char*)__EXT_NATIVE__phone_buttons_last_error
{
    return __EXT_NATIVE__phone_buttons_last_error();
}
- (double)__EXT_NATIVE__phone_buttons_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__phone_buttons_get_info(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__phone_buttons_is_available:(double)button
{
    return __EXT_NATIVE__phone_buttons_is_available(button);
}
- (double)__EXT_NATIVE__phone_buttons_get_availability:(double)button
{
    return __EXT_NATIVE__phone_buttons_get_availability(button);
}
- (double)__EXT_NATIVE__phone_buttons_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__phone_buttons_set_callback(__arg_buffer, __arg_buffer_length);
}
- (double)__EXT_NATIVE__phone_buttons_clear_callback
{
    return __EXT_NATIVE__phone_buttons_clear_callback();
}
- (double)__EXT_NATIVE__phone_buttons_start:(double)group
{
    return __EXT_NATIVE__phone_buttons_start(group);
}
- (double)__EXT_NATIVE__phone_buttons_stop:(double)group
{
    return __EXT_NATIVE__phone_buttons_stop(group);
}
- (double)__EXT_NATIVE__phone_buttons_is_started:(double)group
{
    return __EXT_NATIVE__phone_buttons_is_started(group);
}
- (double)__EXT_NATIVE__phone_buttons_is_ready:(double)group
{
    return __EXT_NATIVE__phone_buttons_is_ready(group);
}
- (double)__EXT_NATIVE__phone_buttons_check:(double)button
{
    return __EXT_NATIVE__phone_buttons_check(button);
}
- (double)__EXT_NATIVE__phone_buttons_get_time
{
    return __EXT_NATIVE__phone_buttons_get_time();
}
- (double)__EXT_NATIVE__phone_buttons_set_merge_play:(double)merge
{
    return __EXT_NATIVE__phone_buttons_set_merge_play(merge);
}
- (double)__EXT_NATIVE__phone_buttons_set_multi_click:(double)multi
{
    return __EXT_NATIVE__phone_buttons_set_multi_click(multi);
}
- (double)__EXT_NATIVE__phone_buttons_set_media_info:(char*)title arg1:(char*)artist
{
    return __EXT_NATIVE__phone_buttons_set_media_info(title, artist);
}
- (double)__EXT_NATIVE__phone_buttons_get_pen:(char*)__ret_buffer arg1:(double)__ret_buffer_length
{
    return __EXT_NATIVE__phone_buttons_get_pen(__ret_buffer, __ret_buffer_length);
}
- (double)__EXT_NATIVE__phone_buttons_get_pen_action:(double)button
{
    return __EXT_NATIVE__phone_buttons_get_pen_action(button);
}
- (double)__EXT_NATIVE__phone_buttons_shutdown
{
    return __EXT_NATIVE__phone_buttons_shutdown();
}
- (double)__EXT_NATIVE__phone_buttons_test_device:(double)on
{
    return __EXT_NATIVE__phone_buttons_test_device(on);
}
- (double)__EXT_NATIVE__phone_buttons_test_event:(double)button arg1:(double)phase
{
    return __EXT_NATIVE__phone_buttons_test_event(button, phase);
}
- (double)__EXT_NATIVE__phone_buttons_test_set_availability:(double)button arg1:(double)availability
{
    return __EXT_NATIVE__phone_buttons_test_set_availability(button, availability);
}
- (double)__EXT_NATIVE__phone_buttons_test_pen:(double)present arg1:(double)x arg2:(double)y arg3:(double)distance arg4:(double)pressure
{
    return __EXT_NATIVE__phone_buttons_test_pen(present, x, y, distance, pressure);
}
- (double)__EXT_NATIVE__phone_buttons_test_leave
{
    return __EXT_NATIVE__phone_buttons_test_leave();
}
- (double)__EXT_NATIVE__GMPhoneButtons_invocation_handler:(char*)__arg_buffer arg1:(double)__arg_buffer_length
{
    return __EXT_NATIVE__GMPhoneButtons_invocation_handler(__arg_buffer, __arg_buffer_length);
}
@end

