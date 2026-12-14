#!/bin/bash
# On the Mac with the Android emulator running: installs the -Real APK and, while its autotest waits, presses media keys, the volume
# keys and a pen. Never a phone: only emulator-5554.
#     bash gpb_emu_real.sh <apk>
A="$HOME/Library/Android/sdk/platform-tools/adb -s emulator-5554"; P=com.kaguva.gmphonebuttons
$A shell getprop ro.kernel.qemu | grep -q 1 || { echo "no emulator"; exit 1; }
$A uninstall $P > /dev/null 2>&1; $A install -r -g "$1" | tail -1; $A logcat -c
$A shell am start -W -n "$P/$P.RunnerActivity" | grep -E "Status|Error"
wait_for() { for i in $(seq 1 $2); do $A logcat -d 2>/dev/null | grep -q "$1" && return 0; sleep 0.5; done; echo "never saw: $1"; return 1; }
wait_for "GPB:   press now" 240
sleep 1
$A shell dumpsys media_session | grep -E "Media button session|com.kaguva" | head -4
$A shell input keyevent 25; sleep 0.4                                  # volume down
$A shell input stylus motionevent DOWN 600 500; sleep 0.3
$A shell input stylus motionevent MOVE 640 520; $A shell input stylus motionevent UP 640 520; sleep 0.5
$A shell cmd media_session dispatch play-pause; sleep 0.7              # as headphones do: through the media session
$A shell input keyevent 87; sleep 0.7                                  # next, as a key of the window
$A shell cmd media_session dispatch previous
wait_for "RESULT=" 240
$A logcat -d | grep -E "GPB: |GMPhoneButtons|FATAL|AndroidRuntime" | sed 's/^[0-9-]* [0-9:.]* *[0-9]* *[0-9]* //'
$A exec-out screencap -p > /tmp/gpb_emu.png
$A shell am force-stop $P; $A uninstall $P > /dev/null
