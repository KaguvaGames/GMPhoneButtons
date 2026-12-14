# S Pen

| What | Needs |
|---|---|
| Pen over the screen, its button, its eraser end | nothing: standard Android pen events |
| Air actions: click, double click, moving the pen left, right, up, down or in a circle, away from the screen | the extension option below, a pen with Bluetooth, and **the player's yes** |

Samsung's SDK is **not needed** and not included. Samsung has one (the S Pen Remote SDK) for the pen's raw movement; this extension doesn't use it.

## Air actions

1. Switch the extension option **Android: S Pen air actions** on. It writes Samsung's `REMOTE_ACTION` entry into the manifest.
2. Start the group: `phone_buttons_start(PhoneButtonGroup.Pen)`.
3. **The player has to allow it once:** Settings > Advanced features > S Pen > Air actions > App actions > your game. New apps are
   switched off there. Samsung hands out a key that switches a game on from the start; ask Samsung for it
   (their page on remote actions has the address).

Because of that, `phone_buttons_get_availability(PhoneButton.PenAirClick)` is `Maybe` on such a phone, and `Yes` after the first one.

- Samsung's system turns each gesture into a key. The extension uses keys phones don't have (the coloured keys, channel up and down of a
  TV remote). On Android TV, leave the option off.
- The names in the player's settings are in `AndroidSource/res/values/gmphonebuttons_strings.xml`: translate them there.
- Phones whose pen has no Bluetooth have no air actions. The button and the pen over the screen still work.

**Never tried on a Samsung phone.** The Android emulator has no S Pen: the entry was checked in the built APK, and the keys were sent by hand.
