package ${YYAndroidPackageName};
import static com.gamemaker.ExtensionCore.ExtBridge.GMPhoneButtonsBridge.*;
import java.lang.String;
import java.nio.ByteBuffer;

public class GMPhoneButtonsInternal extends RunnerSocial {
    public double __EXT_NATIVE__GMPhoneButtons_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__GMPhoneButtons_invocation_handler(__ret_buffer, __ret_buffer_length);
    }
    public String __EXT_NATIVE__phone_buttons_get_version()
    {
        return __EXT_JNI__phone_buttons_get_version();
    }
    public String __EXT_NATIVE__phone_buttons_last_error()
    {
        return __EXT_JNI__phone_buttons_last_error();
    }
    public double __EXT_NATIVE__phone_buttons_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__phone_buttons_get_info(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__phone_buttons_is_available(double button)
    {
        return __EXT_JNI__phone_buttons_is_available(button);
    }
    public double __EXT_NATIVE__phone_buttons_get_availability(double button)
    {
        return __EXT_JNI__phone_buttons_get_availability(button);
    }
    public double __EXT_NATIVE__phone_buttons_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length)
    {
        return __EXT_JNI__phone_buttons_set_callback(__arg_buffer, __arg_buffer_length);
    }
    public double __EXT_NATIVE__phone_buttons_clear_callback()
    {
        return __EXT_JNI__phone_buttons_clear_callback();
    }
    public double __EXT_NATIVE__phone_buttons_start(double group)
    {
        return __EXT_JNI__phone_buttons_start(group);
    }
    public double __EXT_NATIVE__phone_buttons_stop(double group)
    {
        return __EXT_JNI__phone_buttons_stop(group);
    }
    public double __EXT_NATIVE__phone_buttons_is_started(double group)
    {
        return __EXT_JNI__phone_buttons_is_started(group);
    }
    public double __EXT_NATIVE__phone_buttons_is_ready(double group)
    {
        return __EXT_JNI__phone_buttons_is_ready(group);
    }
    public double __EXT_NATIVE__phone_buttons_check(double button)
    {
        return __EXT_JNI__phone_buttons_check(button);
    }
    public double __EXT_NATIVE__phone_buttons_get_time()
    {
        return __EXT_JNI__phone_buttons_get_time();
    }
    public double __EXT_NATIVE__phone_buttons_set_merge_play(double merge)
    {
        return __EXT_JNI__phone_buttons_set_merge_play(merge);
    }
    public double __EXT_NATIVE__phone_buttons_set_multi_click(double multi)
    {
        return __EXT_JNI__phone_buttons_set_multi_click(multi);
    }
    public double __EXT_NATIVE__phone_buttons_set_media_info(String title, String artist)
    {
        return __EXT_JNI__phone_buttons_set_media_info(title, artist);
    }
    public double __EXT_NATIVE__phone_buttons_get_pen(ByteBuffer __ret_buffer, double __ret_buffer_length)
    {
        return __EXT_JNI__phone_buttons_get_pen(__ret_buffer, __ret_buffer_length);
    }
    public double __EXT_NATIVE__phone_buttons_get_pen_action(double button)
    {
        return __EXT_JNI__phone_buttons_get_pen_action(button);
    }
    public double __EXT_NATIVE__phone_buttons_shutdown()
    {
        return __EXT_JNI__phone_buttons_shutdown();
    }
    public double __EXT_NATIVE__phone_buttons_test_device(double on)
    {
        return __EXT_JNI__phone_buttons_test_device(on);
    }
    public double __EXT_NATIVE__phone_buttons_test_event(double button, double phase)
    {
        return __EXT_JNI__phone_buttons_test_event(button, phase);
    }
    public double __EXT_NATIVE__phone_buttons_test_set_availability(double button, double availability)
    {
        return __EXT_JNI__phone_buttons_test_set_availability(button, availability);
    }
    public double __EXT_NATIVE__phone_buttons_test_pen(double present, double x, double y, double distance, double pressure)
    {
        return __EXT_JNI__phone_buttons_test_pen(present, x, y, distance, pressure);
    }
    public double __EXT_NATIVE__phone_buttons_test_leave()
    {
        return __EXT_JNI__phone_buttons_test_leave();
    }
}