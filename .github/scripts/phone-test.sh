#!/usr/bin/env bash
# Installs the APK on the emulator, plays a few seconds and saves screenshots to shots/
set -u
mkdir -p shots
PKG=com.yonatanglikberg.emberwick
shot() { adb exec-out screencap -p > "shots/$1.png"; }
# Centre of the on-screen element whose text or label is $1
center() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1
  adb pull /sdcard/ui.xml ui.xml >/dev/null 2>&1
  python3 - "$1" <<'PY'
import re, sys, xml.etree.ElementTree as E
t = sys.argv[1]
for n in E.parse('ui.xml').iter('node'):
    if n.get('text') == t or n.get('content-desc') == t:
        a = list(map(int, re.findall(r'\d+', n.get('bounds'))))
        print((a[0] + a[2]) // 2, (a[1] + a[3]) // 2)
        break
PY
}

adb install -r "$1" || exit 1
adb shell am start -W -n $PKG/.MainActivity
sleep 20
shot 0-first-launch
# Android shows a one-time "Viewing full screen" tip the first time; close it like a person would
G=$(center "Got it"); [ -n "$G" ] && { echo "Closing the full screen tip"; adb shell input tap $G; sleep 2; }
shot 1-menu
adb shell wm size | tee shots/screen-size.txt

P=$(center "Play"); echo "Play button at: $P"
[ -n "$P" ] || { cp ui.xml shots/ui-menu.xml; echo "Play button not found"; exit 1; }
adb shell input tap $P
sleep 4
shot 2-playing

R=$(center "Move right"); J=$(center "Jump"); echo "Right: $R  Jump: $J"
[ -n "$R" ] && [ -n "$J" ] || { cp ui.xml shots/ui-play.xml; echo "Pad buttons not found"; exit 1; }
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

adb logcat -d > shots/logcat.txt
grep -E "Uncaught|\[ERROR:|Console.*error" shots/logcat.txt | grep -i -v "fonts\.g" > shots/js-errors.txt || true
adb shell pidof $PKG >/dev/null || { echo "The app is not running any more"; exit 1; }
if [ -s shots/js-errors.txt ]; then echo "Possible errors:"; head -40 shots/js-errors.txt; fi
echo "Phone test finished"
