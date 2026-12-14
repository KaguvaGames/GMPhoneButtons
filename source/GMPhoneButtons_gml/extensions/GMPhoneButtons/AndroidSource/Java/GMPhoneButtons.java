package ${YYAndroidPackageName};

import android.view.KeyEvent;
import android.view.MotionEvent;
import com.gamemaker.GMPhoneButtons.GMPhoneButtonsInput;

public final class GMPhoneButtons extends GMPhoneButtonsInternal {
    public GMPhoneButtons() {
        __EXT_NATIVE__phone_buttons_get_version(); // loads the library
        GMPhoneButtonsInput.attach(RunnerActivity.CurrentActivity);
    }

    @Override
    public boolean dispatchKeyEvent(KeyEvent event) { return GMPhoneButtonsInput.key(event); }

    // The pen is only watched: the game gets its touches as always
    @Override
    public boolean onTouchEvent(final MotionEvent event) { GMPhoneButtonsInput.pen(event); return false; }

    @Override
    public boolean onGenericMotionEvent(MotionEvent event) { GMPhoneButtonsInput.pen(event); return false; }

    // Not onPause: that is also a question of the system in front of the game
    @Override
    public void onStop() { GMPhoneButtonsInput.away(true); }

    @Override
    public void onStart() { GMPhoneButtonsInput.away(false); }

    @Override
    public void onResume() { GMPhoneButtonsInput.away(false); }
}
