// ##### extgen :: Auto-generated file do not edit!! #####

#pragma once
#include "core/GMExtUtils.h"

// Internal function used for fetching dispatched function calls to GML
GMEXPORT double __EXT_NATIVE__GMPhoneButtons_invocation_handler(char* __ret_buffer, double __ret_buffer_length);

GMEXPORT char* __EXT_NATIVE__phone_buttons_get_version();
GMEXPORT char* __EXT_NATIVE__phone_buttons_last_error();
GMEXPORT double __EXT_NATIVE__phone_buttons_get_info(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__phone_buttons_is_available(double button);
GMEXPORT double __EXT_NATIVE__phone_buttons_get_availability(double button);
GMEXPORT double __EXT_NATIVE__phone_buttons_set_callback(char* __arg_buffer, double __arg_buffer_length);
GMEXPORT double __EXT_NATIVE__phone_buttons_clear_callback();
GMEXPORT double __EXT_NATIVE__phone_buttons_start(double group);
GMEXPORT double __EXT_NATIVE__phone_buttons_stop(double group);
GMEXPORT double __EXT_NATIVE__phone_buttons_is_started(double group);
GMEXPORT double __EXT_NATIVE__phone_buttons_is_ready(double group);
GMEXPORT double __EXT_NATIVE__phone_buttons_check(double button);
GMEXPORT double __EXT_NATIVE__phone_buttons_get_time();
GMEXPORT double __EXT_NATIVE__phone_buttons_set_merge_play(double merge);
GMEXPORT double __EXT_NATIVE__phone_buttons_set_multi_click(double multi);
GMEXPORT double __EXT_NATIVE__phone_buttons_set_media_info(char* title, char* artist);
GMEXPORT double __EXT_NATIVE__phone_buttons_get_pen(char* __ret_buffer, double __ret_buffer_length);
GMEXPORT double __EXT_NATIVE__phone_buttons_get_pen_action(double button);
GMEXPORT double __EXT_NATIVE__phone_buttons_shutdown();
GMEXPORT double __EXT_NATIVE__phone_buttons_test_device(double on);
GMEXPORT double __EXT_NATIVE__phone_buttons_test_event(double button, double phase);
GMEXPORT double __EXT_NATIVE__phone_buttons_test_set_availability(double button, double availability);
GMEXPORT double __EXT_NATIVE__phone_buttons_test_pen(double present, double x, double y, double distance, double pressure);
GMEXPORT double __EXT_NATIVE__phone_buttons_test_leave();

