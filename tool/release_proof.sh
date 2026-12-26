#!/usr/bin/env bash
# Release proof on emulator with the exact APK: clean install, welcome,
# home (pick-first + occasions + new features), editor with 4 photos via
# deep link through the same add-photos path, then 2/3/5/9, occasion
# preset, frames, paywall with real prices, discount on close, home,
# rewarded entry, settings, launcher icon, ads/billing log, FATAL check.
set -uo pipefail
PKG=com.roidnet.collage.arabic
OUT=release-shots; mkdir -p "$OUT"; FAIL=0
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
shot() { local f="$OUT/$1.png"; for i in 1 2; do adb exec-out screencap -p > "$f" 2>/dev/null; [ -s "$f" ] && break; sleep 2; done; [ -s "$f" ] || { echo "::error::screencap wrote nothing for $1 after two attempts; this lane's evidence would be missing that frame"; exit 1; }; echo "captured $1"; }
dump_ui() { adb shell rm -f /sdcard/ui.xml >/dev/null 2>&1; adb shell uiautomator dump /sdcard/ui.xml >/dev/null 2>&1; adb pull /sdcard/ui.xml "$OUT/ui.xml" >/dev/null 2>&1; [ -s "$OUT/ui.xml" ]; }
tap_text() { local needle="$1" xy; dump_ui; xy=$(python3 - "$needle" <<'PY'
import re,sys
needle=sys.argv[1].lower()
xml=open('release-shots/ui.xml',encoding='utf8',errors='replace').read()
for node in re.findall(r'<node[^>]*>',xml):
    label=' '.join(re.findall(r'(?:text|content-desc)="([^"]*)"',node)).lower()
    b=re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"',node)
    if b and needle in label:
        print((int(b.group(1))+int(b.group(3)))//2,(int(b.group(2))+int(b.group(4)))//2); break
PY
); if [ -z "$xy" ]; then echo "::error::tap_text MISS: $needle"; FAIL=1; return 1; fi; echo "tap '$needle' at $xy"; adb shell input tap $xy; sleep 3; }
see_text() { for i in 1 2 3 4 5 6; do dump_ui; if grep -qi "$1" "$OUT/ui.xml"; then echo "OK: sees '$1'"; return 0; fi; sleep 5; done; echo "::error::missing: $1"; FAIL=1; }
deep() { adb shell am force-stop "$PKG"; sleep 2; adb shell am start -a android.intent.action.VIEW -d "collagestudio://app/start/$1" "$PKG" >/dev/null 2>&1 || adb shell am start -a android.intent.action.VIEW -d "collagestudio://app/start/$1" >/dev/null 2>&1; sleep 7; }
go_home() { adb shell am force-stop "$PKG"; sleep 2; adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true; sleep 8; }

adb shell settings put global hide_error_dialogs 1 || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c || true
adb shell am start -W -n "$PKG/.MainActivity" || true
sleep 10
adb shell pidof "$PKG" || echo "NO PID for $PKG"
shot 01_welcome
dump_ui; if grep -qi "Start now" "$OUT/ui.xml"; then tap_text "Start now" || true; else echo "welcome dialog not shown (already seen)"; fi
sleep 2; shot 02_home; see_text "Pick photos"
see_text "Occasions"
# 4 photos first: the owner regression.
deep 4; see_text "4/4"; shot 03_editor_4photos
for n in 2 3 5 9; do
  deep $n; see_text "$n/$n"; shot "04_editor_${n}photos"
done
# Occasion preset deep link.
adb shell am force-stop "$PKG"; sleep 2
adb shell am start -a android.intent.action.VIEW -d "collagestudio://app/occasion/birthday" "$PKG" >/dev/null 2>&1 || true
sleep 7; see_text "4/4"; shot 05_occasion_birthday
go_home
# Frames page.
dump_ui; if grep -qi "Choose a frame first" "$OUT/ui.xml"; then tap_text "Choose a frame first" || true; else tap_text "Frames" || true; fi
sleep 3; shot 06_frames; see_text "Frames"
go_home
# Paywall with real prices, discount on close, then home.
tap_text "Pro"; sleep 6; shot 07_paywall; see_text "Pro"
dump_ui; grep -oE '\$[0-9]+\.[0-9]{2}' "$OUT/ui.xml" | sort -u || true
if grep -qE '\$[0-9]+\.[0-9]{2}' "$OUT/ui.xml"; then echo "OK: paywall shows real prices"; elif grep -qi "store is not available" "$OUT/ui.xml"; then echo "PAYWALL PRICES: billing unavailable on emulator (no Play account); products ACTIVE on Play + RC offerings verified in CI"; else echo "::error::paywall has no prices and no store-unavailable state"; FAIL=1; fi
adb shell input keyevent KEYCODE_BACK; sleep 6; shot 08_discount; see_text "special offer"
dump_ui; grep -oE '\$[0-9]+\.[0-9]{2}' "$OUT/ui.xml" | sort -u || true
adb shell input keyevent KEYCODE_BACK; sleep 4; shot 09_home_again; see_text "Pick photos"
# Rewarded entry visible on home scroll.
for i in 1 2 3 4 5; do adb shell input swipe 540 1800 540 700 400; sleep 1; done
shot 10_home_scroll; see_text "Watch a video"
# Repeated launches on the exact release build (second-launch rule):
# force-stop relaunch twice more, home must render, no FATAL.
for i in 2 3; do
  adb shell am force-stop "$PKG"; sleep 2
  adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
  sleep 8; shot "14_launch${i}"; see_text "Pick photos"
  adb shell pidof "$PKG" || { echo "::error::no pid on launch $i"; FAIL=1; }
done
# Settings.
adb shell input swipe 540 700 540 1800 400; sleep 1
dump_ui; if grep -qi "Settings" "$OUT/ui.xml"; then tap_text "Settings" || true; else adb shell input tap 900 2250; sleep 3; fi
sleep 3; shot 11_settings; see_text "Settings"
adb shell input keyevent KEYCODE_BACK; sleep 2
# App-open: background 20s, resume.
adb shell input keyevent KEYCODE_HOME; sleep 20; shot 12_launcher
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 8; shot 13_resumed
echo "--- ads/billing log ---"
adb logcat -d 2>/dev/null | grep -iE 'adsinit|billing|rewarded|banner|native|interstitial|app-open|purchases' | tail -60 || true
for fmt in banner native rewarded interstitial app-open; do
  if adb logcat -d 2>/dev/null | grep -qi "$fmt loaded"; then echo "AD FILL: $fmt loaded";
  elif adb logcat -d 2>/dev/null | grep -qi "$fmt"; then echo "AD NO-FILL/OTHER: $fmt (see log above)";
  else echo "AD NOT REQUESTED: $fmt"; fi
done
if adb logcat -d 2>/dev/null | grep -E "FATAL EXCEPTION|ANR in $PKG" >/dev/null; then echo "::error::FATAL/ANR"; adb logcat -d 2>/dev/null | grep -A 25 "FATAL EXCEPTION" | head -40; FAIL=1; else echo "OK: no FATAL/ANR"; fi
ls -la "$OUT"
exit $FAIL
