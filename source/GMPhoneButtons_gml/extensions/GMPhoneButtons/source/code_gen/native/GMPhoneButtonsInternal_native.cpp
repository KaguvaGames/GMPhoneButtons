// ##### extgen :: Auto-generated file do not edit!! #####

#include "GMPhoneButtonsInternal_native.h"
#include "GMPhoneButtonsInternal_exports.h"

using namespace gm_structs;
using namespace gm::wire::codec;

static gm::runtime::DispatchQueue __dispatch_queue;

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMPhoneButtons_invocation_handler(char* __ret_buffer, double __ret_buffer_length)
{
    gm::byteio::BufferWriter __bw{ __ret_buffer, static_cast<size_t>(__ret_buffer_length) };
    return __dispatch_queue.fetch(__bw);
}

GMEXPORT char* __EXT_NATIVE__phone_buttons_get_version()
{
    static std::string __result;
    __result = phone_buttons_get_version();
    return (char*)__result.c_str();
}

GMEXPORT char* __EXT_NATIVE__phone_buttons_last_error()
{
    static std::string __result;
    __result = phone_buttons_last_error();
    return (char*)__result.c_str();
}

GMEXPORT double __EXT_NATIVE__phone_buttons_get_info(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = phone_buttons_get_info();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PhoneButtonsInfo
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_is_available(double button)
{
    auto&& __result = phone_buttons_is_available(static_cast<std::int32_t>(button));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_get_availability(double button)
{
    auto&& __result = phone_buttons_get_availability(static_cast<std::int32_t>(button));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_set_callback(char* __arg_buffer, double __arg_buffer_length)
{
    gm::byteio::BufferReader __br{__arg_buffer, static_cast<size_t>(__arg_buffer_length)};

    // field: callback, type: Function
    gm::wire::GMFunction callback = gm::wire::codec::readFunction(__br, &__dispatch_queue);

    phone_buttons_set_callback(callback);
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_clear_callback()
{
    phone_buttons_clear_callback();
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_start(double group)
{
    auto&& __result = phone_buttons_start(static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_stop(double group)
{
    auto&& __result = phone_buttons_stop(static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_is_started(double group)
{
    auto&& __result = phone_buttons_is_started(static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_is_ready(double group)
{
    auto&& __result = phone_buttons_is_ready(static_cast<std::int32_t>(group));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_check(double button)
{
    auto&& __result = phone_buttons_check(static_cast<std::int32_t>(button));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_get_time()
{
    auto&& __result = phone_buttons_get_time();
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_set_merge_play(double merge)
{
    phone_buttons_set_merge_play(static_cast<bool>(merge));
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_set_multi_click(double multi)
{
    phone_buttons_set_multi_click(static_cast<bool>(multi));
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_set_media_info(char* title, char* artist)
{
    auto&& __result = phone_buttons_set_media_info(title, artist);
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_get_pen(char* __ret_buffer, double __ret_buffer_length)
{
    auto&& __result = phone_buttons_get_pen();
    gm::byteio::BufferWriter __bw{__ret_buffer, static_cast<size_t>(__ret_buffer_length)};

    // return: __result, type: struct PhoneButtonsPen
    gm::wire::codec::writeValue(__bw, __result);
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_get_pen_action(double button)
{
    auto&& __result = phone_buttons_get_pen_action(static_cast<std::int32_t>(button));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_shutdown()
{
    phone_buttons_shutdown();
    return 0;
}

GMEXPORT double __EXT_NATIVE__phone_buttons_test_device(double on)
{
    auto&& __result = phone_buttons_test_device(static_cast<bool>(on));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_test_event(double button, double phase)
{
    auto&& __result = phone_buttons_test_event(static_cast<std::int32_t>(button), static_cast<std::int32_t>(phase));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_test_set_availability(double button, double availability)
{
    auto&& __result = phone_buttons_test_set_availability(static_cast<std::int32_t>(button), static_cast<std::int32_t>(availability));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_test_pen(double present, double x, double y, double distance, double pressure)
{
    auto&& __result = phone_buttons_test_pen(static_cast<bool>(present), static_cast<double>(x), static_cast<double>(y), static_cast<double>(distance), static_cast<double>(pressure));
    return static_cast<double>(__result);
}

GMEXPORT double __EXT_NATIVE__phone_buttons_test_leave()
{
    auto&& __result = phone_buttons_test_leave();
    return static_cast<double>(__result);
}

