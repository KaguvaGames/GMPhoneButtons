package com.gamemaker.ExtensionCore.ExtBridge;
import java.lang.String;
import java.nio.ByteBuffer;
import ${YYAndroidPackageName}.GMExtUtils;

public final class GMPhoneButtonsBridge {
    static {
        // this is the extension lib name
        System.loadLibrary("GMPhoneButtons");
        nativeRegister();
    }
    // this registers the native functions on the C++ layer
    private static native void nativeRegister();

    public static String __EXT_JAVA__GetExtensionOption(String extName, String optName)
    {
        return GMExtUtils.GetExtensionOption(extName, optName);
    }

    public static native double __EXT_JNI__GMPhoneButtons_invocation_handler(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native String __EXT_JNI__phone_buttons_get_version();
    public static native String __EXT_JNI__phone_buttons_last_error();
    public static native double __EXT_JNI__phone_buttons_get_info(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__phone_buttons_is_available(double button);
    public static native double __EXT_JNI__phone_buttons_get_availability(double button);
    public static native double __EXT_JNI__phone_buttons_set_callback(ByteBuffer __arg_buffer, double __arg_buffer_length);
    public static native double __EXT_JNI__phone_buttons_clear_callback();
    public static native double __EXT_JNI__phone_buttons_start(double group);
    public static native double __EXT_JNI__phone_buttons_stop(double group);
    public static native double __EXT_JNI__phone_buttons_is_started(double group);
    public static native double __EXT_JNI__phone_buttons_is_ready(double group);
    public static native double __EXT_JNI__phone_buttons_check(double button);
    public static native double __EXT_JNI__phone_buttons_get_time();
    public static native double __EXT_JNI__phone_buttons_set_merge_play(double merge);
    public static native double __EXT_JNI__phone_buttons_set_multi_click(double multi);
    public static native double __EXT_JNI__phone_buttons_set_media_info(String title, String artist);
    public static native double __EXT_JNI__phone_buttons_get_pen(ByteBuffer __ret_buffer, double __ret_buffer_length);
    public static native double __EXT_JNI__phone_buttons_get_pen_action(double button);
    public static native double __EXT_JNI__phone_buttons_shutdown();
    public static native double __EXT_JNI__phone_buttons_test_device(double on);
    public static native double __EXT_JNI__phone_buttons_test_event(double button, double phase);
    public static native double __EXT_JNI__phone_buttons_test_set_availability(double button, double availability);
    public static native double __EXT_JNI__phone_buttons_test_pen(double present, double x, double y, double distance, double pressure);
    public static native double __EXT_JNI__phone_buttons_test_leave();
}