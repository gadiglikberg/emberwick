#!/usr/bin/env bash
# Installs the APK on the emulator, plays a few seconds and saves screenshots to shots/
set -u
mkdir -p shots
PKG=com.yonatanglikberg.emberwick
shot() { adb exec-out screencap -p > "shots/$1.png"; }
read W H < <(adb shell wm size | grep -o '[0-9]*x[0-9]*' | tail -1 | tr x ' ')
[ "$W" -lt "$H" ] && { t=$W; W=$H; H=$t; }   # the game runs sideways
# Centre of the on-screen element whose text or label is $1, else the fallback spot ($2,$3 as fractions of the screen)
center() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml ui.xml >/dev/null 2>&1
  python3 - "$1" "${2:-}" "${3:-}" "$W" "$H" <<'PY'
import re, sys, xml.etree.ElementTree as E
t, fx, fy, w, h = sys.argv[1:6]
try:
    for n in E.parse('ui.xml').iter('node'):
        if n.get('text') == t or n.get('content-desc') == t:
            a = list(map(int, re.findall(r'\d+', n.get('bounds'))))
            print((a[0] + a[2]) // 2, (a[1] + a[3]) // 2); sys.exit()
except Exception:
    pass
if fx:
    print(int(float(fx) * int(w)), int(float(fy) * int(h)))
PY
}
# Close system popups that can appear on a fresh emulator
popups() {
  for i in 1 2 3; do
    P=$(center "Got it"); [ -z "$P" ] && P=$(center "Wait")
    [ -z "$P" ] && return
    echo "Closing a system popup at $P"; adb shell input tap $P; sleep 2
  done
}

adb install -r "$1" || exit 1
# Play offline, like a phone with no signal: the app must not need the internet
adb shell svc wifi disable; adb shell svc data disable
adb shell settings put secure immersive_mode_confirmations confirmed
adb shell am start -W -n $PKG/.MainActivity
sleep 20
shot 0-first-launch
popups
shot 1-menu
# A blank screen compresses to a tiny PNG; a drawn game screen is much bigger
not_blank() { [ "$(stat -c %s "shots/$1.png")" -gt 60000 ] || { echo "Screen $1 looks blank"; exit 1; }; }
not_blank 1-menu
echo "Screen ${W}x${H}"

P=$(center "Play" 0.93 0.81); echo "Play at: $P"
adb shell input tap $P
sleep 4
popups
shot 2-playing
not_blank 2-playing

R=$(center "Move right" 0.195 0.87); J=$(center "Jump" 0.94 0.87); echo "Right: $R  Jump: $J"
adb shell input swipe $R $R 1800
adb shell input tap $J
sleep 0.6
shot 3-moved-and-jumped

adb shell input keyevent KEYCODE_BACK
sleep 2
shot 4-back-pauses
adb shell input keyevent KEYCODE_BACK
sleep 2
shot 5-back-resumes
not_blank 5-back-resumes
adb shell dumpsys activity activities | grep -q "ResumedActivity.*$PKG" || { echo "The app closed after Back"; exit 1; }

adb logcat -d > shots/logcat.txt
grep -E "Uncaught|chromium.*Console" shots/logcat.txt > shots/js-messages.txt || true
grep -A12 "FATAL EXCEPTION" shots/logcat.txt | grep -B1 -A11 "Process: $PKG" > shots/crashes.txt || true  # only our app's crashes, not the emulator's tools
adb shell pidof $PKG >/dev/null || { echo "The app is not running any more"; exit 1; }
[ -s shots/crashes.txt ] && { echo "Crash found:"; head -40 shots/crashes.txt; exit 1; }
[ -s shots/js-messages.txt ] && { echo "Game messages:"; head -40 shots/js-messages.txt; }

# Admin app: installs next to the normal game and asks for the admin key first.
# The real key is never used here (this log is public); a wrong key must be refused.
if [ -n "${2:-}" ]; then
  APKG=$PKG.admin
  adb install -r "$2" || exit 1
  adb shell am start -W -n $APKG/$PKG.MainActivity
  sleep 15
  popups
  shot 6-admin-asks-for-key
  not_blank 6-admin-asks-for-key
  U=$(center "Unlock"); [ -n "$U" ] || { echo "The admin app did not ask for the key"; exit 1; }
  I=$(center "Admin key" 0.5 0.3); adb shell input tap $I; sleep 1
  adb shell input text wrongkey; sleep 1
  adb shell input keyevent KEYCODE_ENTER; sleep 2
  shot 7-admin-wrong-key
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml ui.xml >/dev/null 2>&1
  grep -q "That key is not right" ui.xml || { echo "A wrong key was not refused"; exit 1; }
  adb shell pm list packages | grep -Eq "^package:$PKG[[:space:]]*$" || { echo "The normal game was replaced"; exit 1; }
  adb logcat -d | grep -A12 "FATAL EXCEPTION" | grep -B1 -A11 "Process: $PKG" > shots/crashes.txt || true
  [ -s shots/crashes.txt ] && { echo "Crash found:"; head -40 shots/crashes.txt; exit 1; }
fi
echo "Phone test finished"
