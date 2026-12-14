// ##### extgen :: Auto-generated file do not edit!! #####

#import <Foundation/Foundation.h>

@interface GMPhoneButtonsInternal : NSObject
- (char*)__EXT_NATIVE__phone_buttons_get_version;
- (char*)__EXT_NATIVE__phone_buttons_last_error;
- (double)__EXT_NATIVE__phone_buttons_get_info:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__phone_buttons_is_available:(double)button;
- (double)__EXT_NATIVE__phone_buttons_get_availability:(double)button;
- (double)__EXT_NATIVE__phone_buttons_set_callback:(char*)__arg_buffer arg1:(double)__arg_buffer_length;
- (double)__EXT_NATIVE__phone_buttons_clear_callback;
- (double)__EXT_NATIVE__phone_buttons_start:(double)group;
- (double)__EXT_NATIVE__phone_buttons_stop:(double)group;
- (double)__EXT_NATIVE__phone_buttons_is_started:(double)group;
- (double)__EXT_NATIVE__phone_buttons_is_ready:(double)group;
- (double)__EXT_NATIVE__phone_buttons_check:(double)button;
- (double)__EXT_NATIVE__phone_buttons_get_time;
- (double)__EXT_NATIVE__phone_buttons_set_merge_play:(double)merge;
- (double)__EXT_NATIVE__phone_buttons_set_multi_click:(double)multi;
- (double)__EXT_NATIVE__phone_buttons_set_media_info:(char*)title arg1:(char*)artist;
- (double)__EXT_NATIVE__phone_buttons_get_pen:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
- (double)__EXT_NATIVE__phone_buttons_get_pen_action:(double)button;
- (double)__EXT_NATIVE__phone_buttons_shutdown;
- (double)__EXT_NATIVE__phone_buttons_test_device:(double)on;
- (double)__EXT_NATIVE__phone_buttons_test_event:(double)button arg1:(double)phase;
- (double)__EXT_NATIVE__phone_buttons_test_set_availability:(double)button arg1:(double)availability;
- (double)__EXT_NATIVE__phone_buttons_test_pen:(double)present arg1:(double)x arg2:(double)y arg3:(double)distance arg4:(double)pressure;
- (double)__EXT_NATIVE__phone_buttons_test_leave;
- (double)__EXT_NATIVE__GMPhoneButtons_invocation_handler:(char*)__ret_buffer arg1:(double)__ret_buffer_length;
@end

