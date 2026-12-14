package com.gamemaker.GMPhoneButtons;

import android.app.Activity;
import android.content.Context;
import android.content.Intent;
import android.content.pm.ActivityInfo;
import android.content.pm.PackageManager;
import android.media.AudioAttributes;
import android.media.AudioDeviceInfo;
import android.media.AudioFormat;
import android.media.AudioManager;
import android.media.AudioTrack;
import android.media.MediaMetadata;
import android.media.session.MediaSession;
import android.media.session.PlaybackState;
import android.os.Build;
import android.os.Handler;
import android.os.Looper;
import android.os.SystemClock;
import android.util.Log;
import android.view.InputDevice;
import android.view.KeyCharacterMap;
import android.view.KeyEvent;
import android.view.MotionEvent;

import java.nio.charset.StandardCharsets;

/** Keys, media session and pen for GMPhoneButtons' C++ (src/platform/gpb_android.cpp). */
public final class GMPhoneButtonsInput {

    static { System.loadLibrary("GMPhoneButtons"); }

    // The values of spec.gmidl
    private static final int MEDIA = 0, CAPTURE = 1, PEN = 2;
    private static final int CLICK = 0, DOWN = 1, UP = 2, CANCELLED = 3;
    private static final int NEVER = 0, NOT_NOW = 1, MAYBE = 2, YES = 3;
    private static final int CAPTURE_FIRST = 8, CAPTURE_SECOND = 9, PEN_BUTTON = 10, PEN_BUTTON_2 = 11, PEN_ERASER = 12, PEN_HOVER = 15, AIR = 16;
    // The keys that res/xml/gmphonebuttons_air.xml asks Samsung's system for, in the order of PhoneButton.PenAirClick and so on
    private static final int[] AIR_KEYS = { KeyEvent.KEYCODE_PROG_RED, KeyEvent.KEYCODE_PROG_GREEN, KeyEvent.KEYCODE_PROG_YELLOW, KeyEvent.KEYCODE_PROG_BLUE,
        KeyEvent.KEYCODE_CHANNEL_UP, KeyEvent.KEYCODE_CHANNEL_DOWN, KeyEvent.KEYCODE_GUIDE, KeyEvent.KEYCODE_DVR };

    private static Context context;
    private static final boolean[] on = new boolean[3];
    private static boolean air;
    private static volatile boolean away;
    private static String title = "", artist = "";
    private static MediaSession session;
    private static AudioTrack silence;
    private static int penButtons;
    private static boolean eraser;
    private static final Handler main = new Handler(Looper.getMainLooper());

    private static native void nativeInit();
    private static native void nativeButton(int button, int phase, String source);
    private static native void nativePen(boolean present, boolean touching, double x, double y, double distance, double pressure, double tilt, double direction);
    private static native void nativeLeft();

    private GMPhoneButtonsInput() { }

    public static void attach(Activity activity) {
        if (activity == null || context != null) return;
        context = activity.getApplicationContext();
        try {
            ActivityInfo info = activity.getPackageManager().getActivityInfo(activity.getComponentName(), PackageManager.GET_META_DATA);
            air = info.metaData != null && info.metaData.containsKey("com.samsung.android.support.REMOTE_ACTION");
        } catch (Exception e) {
            Log.w("GMPhoneButtons", "no activity info: " + e);
        }
        nativeInit();
    }

    // ------------------------------------------------------------------------------------------------ what there is

    private static boolean samsungPen() { return context.getPackageManager().hasSystemFeature("com.sec.feature.spen_usp"); }

    static int headphones() {
        AudioManager a = (AudioManager) context.getSystemService(Context.AUDIO_SERVICE);
        if (a == null || Build.VERSION.SDK_INT < 23) return 0;
        for (AudioDeviceInfo d : a.getDevices(AudioManager.GET_DEVICES_OUTPUTS)) {
            int t = d.getType();
            if (t == AudioDeviceInfo.TYPE_WIRED_HEADSET || t == AudioDeviceInfo.TYPE_WIRED_HEADPHONES || t == AudioDeviceInfo.TYPE_BLUETOOTH_A2DP
                || t == AudioDeviceInfo.TYPE_BLUETOOTH_SCO || t == AudioDeviceInfo.TYPE_USB_HEADSET || t == 26 /* TYPE_BLE_HEADSET */) return 1;
        }
        return 0;
    }

    /** A pen the system knows. Many touch screens say that they could take one: that is only MAYBE. */
    private static int penDevice() {
        if (samsungPen()) return YES;
        int found = NEVER;
        for (int id : InputDevice.getDeviceIds()) {
            InputDevice d = InputDevice.getDevice(id);
            if (d == null || (d.getSources() & InputDevice.SOURCE_STYLUS) != InputDevice.SOURCE_STYLUS) continue;
            if ((d.getSources() & 0x0000C002) == 0x0000C002 /* SOURCE_BLUETOOTH_STYLUS */) return YES;
            found = MAYBE;
        }
        return found;
    }

    static int available(int button) {
        if (button < CAPTURE_FIRST) return headphones() == 0 ? NOT_NOW : button == 0 || button == 4 || button == 5 ? YES : MAYBE;
        if (button == CAPTURE_FIRST) return hasKey(KeyEvent.KEYCODE_VOLUME_DOWN) || hasKey(KeyEvent.KEYCODE_CAMERA) ? YES : NEVER;
        if (button == CAPTURE_SECOND) return hasKey(KeyEvent.KEYCODE_VOLUME_UP) ? YES : NEVER;
        if (button >= AIR) return air && samsungPen() ? MAYBE : NEVER; // the player has to allow them in the settings
        if (button == PEN_BUTTON || button == PEN_HOVER) return penDevice();
        return (button == PEN_BUTTON_2 || button == PEN_ERASER) && penDevice() != NEVER ? MAYBE : NEVER;
    }
    private static boolean hasKey(int code) { return KeyCharacterMap.deviceHasKey(code); }

    // ------------------------------------------------------------------------------------------------ start and stop

    static int start(int group) {
        if (group == PEN && penDevice() == NEVER) return -1;
        on[group] = true;
        if (group == PEN) { penButtons = 0; eraser = false; }
        if (group == MEDIA) main.post(GMPhoneButtonsInput::openSession);
        return 0;
    }
    static int stop(int group) {
        on[group] = false;
        if (group == MEDIA) main.post(GMPhoneButtonsInput::closeSession);
        return 0;
    }
    static int info(byte[] t, byte[] a) {
        title = new String(t, StandardCharsets.UTF_8);
        artist = new String(a, StandardCharsets.UTF_8);
        main.post(GMPhoneButtonsInput::show);
        return 0;
    }

    /** Android sends the buttons to the app that played sound last and has an active session: a short silence makes it this one. */
    private static void openSession() {
        if (!on[MEDIA] || away) return;
        try {
            if (session == null) {
                session = new MediaSession(context, "GMPhoneButtons");
                session.setCallback(new MediaSession.Callback() {
                    @Override public boolean onMediaButtonEvent(Intent intent) {
                        KeyEvent e = intent.getParcelableExtra(Intent.EXTRA_KEY_EVENT);
                        return e != null && key(e);
                    }
                    // a watch, a car or the system's media controls
                    @Override public void onPlay() { nativeButton(1, CLICK, ""); }
                    @Override public void onPause() { nativeButton(2, CLICK, ""); }
                    @Override public void onStop() { nativeButton(3, CLICK, ""); }
                    @Override public void onSkipToNext() { nativeButton(4, CLICK, ""); }
                    @Override public void onSkipToPrevious() { nativeButton(5, CLICK, ""); }
                    @Override public void onFastForward() { nativeButton(6, CLICK, ""); }
                    @Override public void onRewind() { nativeButton(7, CLICK, ""); }
                }, main);
                session.setFlags(MediaSession.FLAG_HANDLES_MEDIA_BUTTONS | MediaSession.FLAG_HANDLES_TRANSPORT_CONTROLS);
            }
            long can = PlaybackState.ACTION_PLAY | PlaybackState.ACTION_PAUSE | PlaybackState.ACTION_PLAY_PAUSE | PlaybackState.ACTION_STOP
                | PlaybackState.ACTION_SKIP_TO_NEXT | PlaybackState.ACTION_SKIP_TO_PREVIOUS | PlaybackState.ACTION_FAST_FORWARD | PlaybackState.ACTION_REWIND;
            session.setPlaybackState(new PlaybackState.Builder().setActions(can).setState(PlaybackState.STATE_PLAYING, 0, 1, SystemClock.elapsedRealtime()).build());
            session.setActive(true);
            show();
            if (silence == null) {
                byte[] nothing = new byte[8000 * 2];
                silence = new AudioTrack(new AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_GAME).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build(),
                    new AudioFormat.Builder().setSampleRate(8000).setEncoding(AudioFormat.ENCODING_PCM_16BIT).setChannelMask(AudioFormat.CHANNEL_OUT_MONO).build(),
                    nothing.length, AudioTrack.MODE_STATIC, AudioManager.AUDIO_SESSION_ID_GENERATE);
                silence.write(nothing, 0, nothing.length);
                silence.setLoopPoints(0, nothing.length / 2, -1);
            }
            silence.play();
        } catch (Exception e) {
            Log.w("GMPhoneButtons", "media session: " + e);
        }
    }
    private static void closeSession() {
        if (on[MEDIA] && !away) return; // started again meanwhile
        if (silence != null) {
            try { silence.stop(); silence.release(); } catch (Exception e) { Log.w("GMPhoneButtons", "silence: " + e); }
            silence = null;
        }
        if (session != null) { session.setActive(false); session.release(); session = null; }
    }
    private static void show() {
        if (session == null) return;
        String name = title.isEmpty() ? String.valueOf(context.getApplicationInfo().loadLabel(context.getPackageManager())) : title;
        session.setMetadata(new MediaMetadata.Builder().putString(MediaMetadata.METADATA_KEY_TITLE, name).putString(MediaMetadata.METADATA_KEY_ARTIST, artist).build());
    }

    /** The player left the app, or came back. */
    public static void away(boolean yes) {
        if (context == null || yes == away) return;
        away = yes;
        if (yes) { nativeLeft(); penButtons = 0; eraser = false; }
        if (on[MEDIA]) main.post(yes ? GMPhoneButtonsInput::closeSession : GMPhoneButtonsInput::openSession);
    }

    // ------------------------------------------------------------------------------------------------ keys

    /** true: the game has it, the system shall not. */
    public static boolean key(KeyEvent e) {
        int group = MEDIA, button;
        String source = "";
        switch (e.getKeyCode()) {
            case KeyEvent.KEYCODE_HEADSETHOOK: button = 0; source = "headset"; break;
            case KeyEvent.KEYCODE_MEDIA_PLAY_PAUSE: button = 0; break;
            case KeyEvent.KEYCODE_MEDIA_PLAY: button = 1; break;
            case KeyEvent.KEYCODE_MEDIA_PAUSE: button = 2; break;
            case KeyEvent.KEYCODE_MEDIA_STOP: button = 3; break;
            case KeyEvent.KEYCODE_MEDIA_NEXT: button = 4; break;
            case KeyEvent.KEYCODE_MEDIA_PREVIOUS: button = 5; break;
            case KeyEvent.KEYCODE_MEDIA_FAST_FORWARD: case KeyEvent.KEYCODE_MEDIA_SKIP_FORWARD: button = 6; break;
            case KeyEvent.KEYCODE_MEDIA_REWIND: case KeyEvent.KEYCODE_MEDIA_SKIP_BACKWARD: button = 7; break;
            case KeyEvent.KEYCODE_VOLUME_DOWN: group = CAPTURE; button = CAPTURE_FIRST; source = "volume down"; break;
            case KeyEvent.KEYCODE_VOLUME_UP: group = CAPTURE; button = CAPTURE_SECOND; source = "volume up"; break;
            case KeyEvent.KEYCODE_CAMERA: group = CAPTURE; button = CAPTURE_FIRST; source = "camera"; break;
            case 308: group = PEN; button = PEN_BUTTON; break; // KEYCODE_STYLUS_BUTTON_PRIMARY and the next ones, Android 14
            case 309: case 310: group = PEN; button = PEN_BUTTON_2; break;
            case 311: group = PEN; button = PEN_ERASER; source = "pen tail"; break;
            default:
                if (!air || !on[PEN]) return false;
                for (int i = 0; i < AIR_KEYS.length; i++) {
                    if (AIR_KEYS[i] != e.getKeyCode()) continue;
                    if (e.getAction() == KeyEvent.ACTION_DOWN && e.getRepeatCount() == 0) nativeButton(AIR + i, CLICK, "");
                    return true;
                }
                return false;
        }
        if (!on[group]) return false;
        if (e.getAction() == KeyEvent.ACTION_DOWN) { if (e.getRepeatCount() == 0) nativeButton(button, DOWN, source); }
        else if (e.getAction() == KeyEvent.ACTION_UP) nativeButton(button, e.isCanceled() ? CANCELLED : UP, source);
        return true;
    }

    // ------------------------------------------------------------------------------------------------ pen

    public static void pen(MotionEvent e) {
        if (!on[PEN]) return;
        int tool = e.getToolType(0), action = e.getActionMasked();
        if (tool != MotionEvent.TOOL_TYPE_STYLUS && tool != MotionEvent.TOOL_TYPE_ERASER) return;
        if (action == MotionEvent.ACTION_HOVER_EXIT || action == MotionEvent.ACTION_UP || action == MotionEvent.ACTION_CANCEL) {
            // C++ waits a moment: between hovering and touching Android says this too
            nativePen(false, false, 0, 0, 0, 0, 0, 0);
            return;
        }
        boolean touching = action == MotionEvent.ACTION_DOWN || action == MotionEvent.ACTION_MOVE;
        InputDevice d = e.getDevice();
        InputDevice.MotionRange far = d == null ? null : d.getMotionRange(MotionEvent.AXIS_DISTANCE);
        double z = far != null && far.getMax() > 0 ? Math.min(1, e.getAxisValue(MotionEvent.AXIS_DISTANCE) / far.getMax()) : 0;
        // Android's orientation is where the tip points, clockwise from up: the top is on the other side
        double top = 270 - Math.toDegrees(e.getOrientation());
        nativePen(true, touching, e.getX(), e.getY(), touching ? 0 : z, touching ? e.getPressure() : 0,
            Math.toDegrees(e.getAxisValue(MotionEvent.AXIS_TILT)), (top % 360 + 360) % 360);

        int b = e.getButtonState(); // before Android 6 the pen's buttons were reported as the mouse's
        int now = ((b & (MotionEvent.BUTTON_STYLUS_PRIMARY | MotionEvent.BUTTON_SECONDARY)) != 0 ? 1 : 0)
            | ((b & (MotionEvent.BUTTON_STYLUS_SECONDARY | MotionEvent.BUTTON_TERTIARY)) != 0 ? 2 : 0);
        for (int i = 0; i < 2; i++) {
            int bit = 1 << i;
            if ((now & bit) != 0) nativeButton(PEN_BUTTON + i, DOWN, ""); // C++ counts it once
            else if ((penButtons & bit) != 0) nativeButton(PEN_BUTTON + i, UP, "");
        }
        penButtons = now;
        boolean rub = tool == MotionEvent.TOOL_TYPE_ERASER;
        if (rub || eraser) nativeButton(PEN_ERASER, rub ? DOWN : UP, "");
        eraser = rub;
    }
}
