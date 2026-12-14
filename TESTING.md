# Testing

## By itself

The demo's **Tests** page runs everything on a made-up device: every button, key repeat, the same press told twice, play and pause as one
button, double and triple clicks against two slow ones, leaving the app while a button is held, stopping while held, and a pen that
flickers as it lands. Unattended: `GMPHONEBUTTONS_AUTOTEST=1`, the argument `-autotest`, `?autotest=1` in a browser, or the project
configuration `Autotest` for phones. The result is in `gmphonebuttons_autotest_log.txt`, with a picture of each page.

In your own game: `phone_buttons_test_device(true)`, then `phone_buttons_test_event(PhoneButton.Next, PhoneButtonPhase.Click)`.

## Real presses, sent by the system

| Platform | How |
|---|---|
| Windows | `gpb_task.ps1 -Real`: Windows' own media control presses our session, and no other player |
| Linux | `tools/linux/gpb_real.sh`: the media keys of a keyboard, through the desktop (needs xdotool), or the same calls the desktop makes (D-Bus) |
| Android | `tools/mac/gpb_emu_real.sh`: media keys, volume keys and a pen, sent to the emulator |
| Browser | `PLAN=tools/web/plan_real.json`: a pen as the browser's own input, and the functions the page gave to the Media Session |

## By hand, on real devices

Open the demo's **Buttons** page: a button lights up while it is held, and the lower left corner names the last three events.

1. **Headphones** (wired, or AirPods and others): page *Night runner*. Middle button = dash, double click = next, triple = previous.
   Take one AirPod out: iOS sends a pause, which arrives as play / pause. That is normal.
2. **iPad with Apple Pencil:** page *Fireflies*. Hold the pencil over the glass, squeeze it, double-tap it.
3. **Phone with a pen:** the same page. Press the pen's button while it hovers and while it touches.
4. **iPhone volume buttons:** they come only while a camera runs, so the plain demo says *not now*.
   `python tools/with_camera.py <a copy of this repository> <the GMCamera repository>` adds a camera to a copy of the demo: the page *Birds*
   then shows the camera picture behind the birds, and volume down, volume up or Camera Control takes the photo.
   Check too that the volume changes as always on the other pages.
