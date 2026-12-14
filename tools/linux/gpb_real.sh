#!/bin/bash
# On a Linux desktop: runs the game's autotest (the program is $1) and presses play / pause, next and previous of a keyboard while it
# waits for them. The desktop itself hands the keys to the game: xdotool only makes the key presses. Without xdotool, D-Bus calls.
#     bash gpb_real.sh <folder of the built game> <program>
export DISPLAY=${DISPLAY:-:0} XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-/run/user/$(id -u)}
export XAUTHORITY=${XAUTHORITY:-$XDG_RUNTIME_DIR/gdm/Xauthority} DBUS_SESSION_BUS_ADDRESS=${DBUS_SESSION_BUS_ADDRESS:-unix:path=$XDG_RUNTIME_DIR/bus}
S=~/.config/GMPhoneButtons; rm -f $S/gmphonebuttons_autotest_*
cd "$1" || exit 1
GMPHONEBUTTONS_AUTOTEST=1 GMPHONEBUTTONS_REALBUTTONS=1 LD_LIBRARY_PATH="$PWD/assets:/opt/gmrunner-libs:$LD_LIBRARY_PATH" timeout -k 5 300 "./$2" > ~/gmphonebuttons_run.log 2>&1 </dev/null &
G=$!
for i in $(seq 1 240); do [ -f $S/gmphonebuttons_autotest_ready.txt ] && break; sleep 0.5; done
sleep 2
N=$(gdbus call --session --dest org.freedesktop.DBus --object-path /org/freedesktop/DBus --method org.freedesktop.DBus.ListNames | grep -oE "org\.mpris\.MediaPlayer2\.[A-Za-z0-9_.]+" | tail -1)
echo "player on the bus: $N"
gdbus call --session --dest "$N" --object-path /org/mpris/MediaPlayer2 --method org.freedesktop.DBus.Properties.GetAll org.mpris.MediaPlayer2.Player
if command -v xdotool > /dev/null && [ -z "$BUS" ]; then
    for k in XF86AudioPlay XF86AudioNext XF86AudioPrev; do echo "key $k"; xdotool key $k; sleep 0.7; done
else
    for m in PlayPause Next Previous; do echo "D-Bus $m"; gdbus call --session --dest "$N" --object-path /org/mpris/MediaPlayer2 --method org.mpris.MediaPlayer2.Player.$m; sleep 0.7; done
fi
wait $G; echo "exit code: $?"
cat $S/gmphonebuttons_autotest_log.txt
