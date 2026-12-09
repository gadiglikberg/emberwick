#!/usr/bin/env bash
# Opens both iPhone apps on a simulator, checks the game starts and its save survives a restart.
set -u
APPS="$1"; mkdir -p shots; OUT="$PWD/shots"
UDID=$(xcrun simctl list devices available -j | python3 -c '
import json, sys
d = json.load(sys.stdin)["devices"]
phones = [x for r, l in d.items() if "iOS" in r for x in l if x["name"].startswith("iPhone")]
print(phones[-1]["udid"])')
echo "Simulator: $UDID"
xcrun simctl boot "$UDID"; xcrun simctl bootstatus "$UDID" -b >/dev/null
xcrun simctl install "$UDID" "$APPS/Emberwick.app" || exit 1
xcrun simctl install "$UDID" "$APPS/EmberwickAdmin.app" || exit 1

run() {  # bundle id, name: launches once, waits for the game's self-test line
  xcrun simctl launch --terminate-running-process --stdout="$OUT/$2.txt" --stderr="$OUT/$2-err.txt" "$UDID" "$1" -selftest
  for i in $(seq 1 40); do grep -q SELFTEST "$OUT/$2.txt" 2>/dev/null && break; sleep 1; done
  xcrun simctl io "$UDID" screenshot "$OUT/$2.png" >/dev/null 2>&1
  echo "$2: $(grep SELFTEST "$OUT/$2.txt" || echo 'no answer from the game')"
}
fail() { echo "FAILED: $1"; exit 1; }

G=com.yonatanglikberg.emberwick
run $G 1-game-first-launch
run $G 2-game-second-launch
L=$(grep SELFTEST "$OUT/2-game-second-launch.txt") || fail "the game did not start"
case "$L" in *"previous=saved"*) ;; *) fail "progress is not kept after closing the app";; esac
case "$L" in *"app=true"*) ;; *) fail "app layout is off";; esac
case "$L" in *"play=true"*) ;; *) fail "the menu did not load";; esac
case "$L" in *"font=true"*) ;; *) fail "the bundled fonts did not load";; esac
[ "$(stat -f %z "$OUT/2-game-second-launch.png")" -gt 60000 ] || fail "the screen looks blank"

run $G.admin 3-admin
L=$(grep SELFTEST "$OUT/3-admin.txt") || fail "the admin app did not start"
case "$L" in *"admin=1"*) ;; *) fail "the admin app opened the normal game";; esac

xcrun simctl spawn "$UDID" log show --last 3m --predicate 'eventMessage CONTAINS "Emberwick" AND messageType == fault' > "$OUT/faults.txt" 2>/dev/null || true
echo "iPhone test passed"
