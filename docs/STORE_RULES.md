# What the stores allow

Read on Apple's and Google's own pages on 2026-12-13. Rules change: read them again before you publish.

| Button | iOS: App Store | Android: Google Play |
|---|---|---|
| Headphones and media keys | Fine in a game that plays sound | Fine |
| Volume buttons, Camera Control, Action button (group Capture) | **Only for taking pictures or video, while your game's camera runs** | No rule against it found, but players expect the volume buttons to change the volume |
| Apple Pencil squeeze, double tap, hover | Fine. Do what the player chose in the settings: `phone_buttons_get_pen_action` | - |
| S Pen button and hover | - | Fine |
| S Pen air actions | - | Fine, but each player has to switch them on: [S_PEN.md](S_PEN.md) |

## iPhone volume buttons and Camera Control

- **What Apple refuses.** App Review Guideline 2.5.9: apps that change or disable what the standard switches do, such as volume
  up and down, are rejected. Jumping, shooting or opening a menu with the volume buttons is that.
- **What Apple offers.** `AVCaptureEventInteraction` (iOS 17.2) gives those buttons to apps that take pictures, and only while the
  app uses the camera. This extension uses nothing else. It never opens a camera by itself, and it doesn't watch the volume to guess a press.
- **So a game may** use them in a photo game: the player sees the camera picture, and the button takes the photo. Open the
  camera with GMCamera or another extension; the buttons come by themselves as soon as it runs,
  and go back to changing the volume when it stops.
- **A game that opens the camera only to get the buttons** breaks the rule, and would also ask the player for a camera it doesn't use.
- While the buttons are yours, always do something when one is pressed: the volume no longer changes.
- **Not included:** Camera Control's sliding menus (`AVCaptureControl`), which belong to the camera's own session, and the
  silent switch, which has no public API.

Camera Control and volume down both arrive as `Capture`: Apple doesn't tell them apart. `source` is "capture" for both.

## Headphones

- The system sends headphone buttons to the app that plays sound. The extension plays a silence for that while the group is
  on, and only while your game is in front. It asks for no background sound, so there is no background mode to explain (2.5.4).
- While the group is on, the player's own music stops on iOS, as with any app that takes the media buttons. Start it only where
  the buttons are part of the game, and offer a setting.
- **Say so in the game:** "Next = lane down". Players don't expect it.

## Google Play

The Device and Network Abuse page has no rule about volume buttons. Give the group up (`phone_buttons_stop`) when the player is not
in the part of the game that uses them. Accessibility services, the only way to get buttons while the game is away, are not used here.
