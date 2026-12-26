# GMPhoneButtons

The buttons around the screen as game input for GameMaker: headphone and media buttons, volume and camera buttons, Apple Pencil
squeezes and double taps, pen buttons, and the pen that hovers over the glass. Functions start with **`phone_buttons_`**.

## When to use it

**A good choice for:**

- Games played with headphone buttons while the phone's screen matters little, such as lane changes in a runner.
- Drawing or aiming with a pen that floats above the screen, or with the buttons on the pen.

**Better with something else:**

- Volume buttons to jump or shoot on iPhone: Apple refuses such games, so use touch controls.
- Rhythm games: Bluetooth headphone buttons arrive 100 to 300 ms late, so use the screen.
- Games where players listen to their own music: on phones it stops while the headphone buttons belong to the game.

## State (2026-12-23)

| Platform | Autotest | Real presses |
|---|---|---|
| Windows | 354 of 354, with them | Windows' media control: play / pause, next, previous |
| Linux | 354 of 354, with them | D-Bus calls, as the desktop makes them. No keyboard key was pressed |
| macOS | 346 of 346 | none |
| Browser (Edge) | 330 of 330; 339 of 339 with them | a pen as the browser's input; the Media Session handlers called by the test |
| Android 15 emulator | 336 of 336, with them | media keys, volume down, a pen over the screen: all heard |
| iOS simulator | iPhone 344 of 344, iPad 330 of 330 | none |
| Pixel 9 | 347 of 347 with the by-hand part | **a person pressed volume down and volume up: both heard** (2026-12-23) |
| iPhone 13 | 351 of 351 with the by-hand part | **a person pressed Control Center's player buttons: play / pause, next and previous all reached the app**; volume without a camera correctly did not come (2026-12-23) |

The first iPhone run (350 of 351) got every press too, but the Now Playing item was a live stream, so Control Center showed a
*stop* button where the test waited for *play / pause*. The item now has a length and the test also takes stop, play or pause as
the middle button; the confirming run gave play / pause.
To make Control Center show the app at all, the extension keeps the sound session at Playback *without* MixWithOthers while media
buttons are on: GameMaker's iOS runner sets MixWithOthers at launch, and iOS gives Control Center to no app whose sound mixes.

The by-hand test is built with `tools/windows/gpb_apk.ps1 -Hand` (Android). For iOS, the copy's `if (gt_wants("byhand"))` line in
`scr_gpb_tests` is set to `if (true)`. It waits up to 5 minutes, shows the steps big, and flashes each press as it comes.

Not tried with real hardware yet: headphones, Apple Pencil, S Pen, Camera Control, the iPhone's volume buttons with a camera on.
[TESTING.md](TESTING.md) has the list for that. S Pen air actions are built in (the app's manifest is checked), but were never received.

## Quick start

```gml
phone_buttons_set_callback(function(_e)          // a PhoneButtonsEvent
{
    if (!_e.pressed) return;                     // Click and Down; not Up
    if (_e.button == PhoneButton.Next) lane++;
    if (_e.button == PhoneButton.Previous) lane--;
    if (_e.button == PhoneButton.PlayPause) jump();
});
phone_buttons_start(PhoneButtonGroup.Media);     // until phone_buttons_stop(...) the buttons are the game's
```

Show only what the player has:

```gml
if (phone_buttons_is_available(PhoneButton.PlayPause)) text = "Press the middle button of your headphones";
```

`phone_buttons_get_availability(button)` says more: `NotSupported` (never here), `NotNow` (no headphones are connected, no camera
runs), `Maybe` (it works if the player has one, but the system doesn't tell, as with an Apple Pencil) and `Yes`.
A `Maybe` becomes `Yes` with the first press.

The pen, every step:

```gml
phone_buttons_start(PhoneButtonGroup.Pen);

var _pen = phone_buttons_get_pen();
if (_pen.present && !_pen.touching) draw_circle(_pen.x, _pen.y, 10 + _pen.distance * 40, true);
```

## Which buttons, where

| | iOS | Android | Windows | macOS | Linux | Browser |
|---|---|---|---|---|---|---|
| **Media:** play / pause, next, previous, stop | yes | yes | yes | yes | yes | yes, after the first click |
| seek forward and backward | yes | yes | yes | yes | - | yes |
| **Capture:** volume down and up, camera button | iOS 17.2+, **only while the game's camera runs** | volume keys, camera key | - | - | - | - |
| **Pen:** the button on the barrel, eraser end | - | yes | - | - | - | yes |
| pen over the screen: place, distance, tilt | iPad, iOS 16.1+ | yes | - | - | - | yes, no distance |
| Apple Pencil double tap, squeeze | iPad; squeeze iOS 17.5+ | - | - | - | - | - |
| S Pen air actions | - | [with an option, and the player's yes](docs/S_PEN.md) | - | - | - | - |

**Read [docs/STORE_RULES.md](docs/STORE_RULES.md) before you use the volume buttons on iOS:** the App Store refuses games that use them
for anything but taking pictures.

## Good to know

- **Play, Pause and PlayPause:** many headphones send play and pause in turns for the same button, so they all arrive as
  `PlayPause`. `phone_buttons_set_merge_play(false)` keeps them apart; `source` always has the original.
- **Double and triple clicks** of the middle button are already Next and Previous on iPhones and most Bluetooth headphones. For cable
  headphones with one button, `phone_buttons_set_multi_click(true)` does the same; each press then waits 350 ms.
- **Headphones are slow:** Bluetooth buttons arrive 100 to 300 ms after the press, so they suit a lane change better than a rhythm game.
- **An AirPod taken out of the ear** sends a pause, which arrives as `PlayPause`.
- **The player's own music stops** while the Media group is on, on phones. Start it only where the buttons are part of the game.
- **One app at a time has the media buttons:** the one that played sound last. `phone_buttons_is_ready` is the closest the systems tell.
- **False presses are dropped:** key repeat, the same press told twice, an "up" without a "down", and a pen that flickers while it lands.
- **The player leaves the app:** held buttons end with `Cancelled`, and the media buttons go back to the system until the game is in front again.
- **No buttons here?** `phone_buttons_test_device(true)` puts a made-up device in their place on every platform, and
  `phone_buttons_test_event(...)` presses them.

Functions that change something return a `PhoneButtonsError` (`Ok` is 0); `phone_buttons_last_error()` has the words.

## Demo

`source/GMPhoneButtons_gml`: **Night runner** (headphones), **Birds** (a photo game for the volume buttons), **Fireflies** (they follow a pen),
**Buttons** (all of them, lit while held) and **Tests**. Every game also works with keys and the mouse. [TESTING.md](TESTING.md) says how to try it on real devices.

## Building

`source/GMPhoneButtons_gml/extensions/GMPhoneButtons/source/spec.gmidl` is the API; `src/` is ours; everything in `code_gen` and
`scripts/GMPhoneButtons_API` is made by extgen (`bash tools/mac/extgen.sh`). Windows `tools/windows/gpb_build.ps1`, Linux
`tools/linux/gpb_build.sh`, macOS `tools/mac/gpb_run_mac.sh`, Android `tools/windows/gpb_android.ps1` and `gpb_apk.ps1`, iOS
`tools/mac/gpb_ios_build.sh`, browsers `tools/web/build_wasm.sh`.

No third-party code.

## Support

GMPhoneButtons is free, also in games that you sell (see the licence). If it helps your game, you can support Kaguva Games
on Ko-fi: https://ko-fi.com/kaguva. Tips pay for new extensions and test devices. They are never required.

## Licence

GMPhoneButtons: free to use, also in games you sell. Your game's credits must say "Uses GMPhoneButtons by Kaguva Games". See [LICENSE](LICENSE).
