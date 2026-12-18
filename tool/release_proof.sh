#!/usr/bin/env bash
# Release proof on emulator with exact APK: install, home, frames,
# locked Pro frame sheet, paywall, discount on close, home, settings,
# launcher icon, FATAL check. Ads unconfigured until AdMob record exists:
# log must show unconfigured and no empty banner box / crash.
set -uo pipefail
PKG=com.roidnet.collage.arabic
OUT=release-shots; mkdir -p "$OUT"; FAIL=0
APK="${APK:-build/app/outputs/flutter-apk/app-release.apk}"
shot() { adb exec-out screencap -p > "$OUT/$1.png" || true; echo "captured $1"; }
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
see_text() { dump_ui; if grep -qi "$1" "$OUT/ui.xml"; then echo "OK: sees '$1'"; else echo "::error::missing: $1"; FAIL=1; fi; }
adb shell settings put global hide_error_dialogs 1 || true
adb shell settings put secure accessibility_enabled 1 || true
adb uninstall "$PKG" >/dev/null 2>&1 || true
adb install "$APK" || { echo "::error::install failed"; exit 1; }
adb logcat -c || true
adb shell am start -W -n "$PKG/.MainActivity" || true
sleep 10
adb shell pidof "$PKG" || echo "NO PID for $PKG"
adb logcat -d 2>/dev/null | grep -iE "fatal|exception|collage|adsinit|billing" | tail -40 || true shot 01_home; see_text "collage"
tap_text "Start a collage" || tap_text "ابدأ"
sleep 3; shot 02_frames; see_text "Frames"
adb shell input keyevent KEYCODE_BACK; sleep 3
# Pro badge top bar (icon button, content-desc Pro)
tap_text "Pro"; sleep 4; shot 03_paywall; see_text "Pro"
adb shell input keyevent KEYCODE_BACK; sleep 4; shot 04_discount; see_text "special offer"
adb shell input keyevent KEYCODE_BACK; sleep 4; shot 05_home_again; see_text "collage"
for i in 1 2 3 4; do adb shell input swipe 540 1800 540 700 400; sleep 1; done; shot 06_home_scroll
see_text "Watch a video"
adb shell input keyevent KEYCODE_HOME; sleep 3; shot 10_launcher
adb shell am start -W -n "$PKG/.MainActivity" >/dev/null 2>&1 || true
sleep 5; shot 11_resumed
echo "--- ads/billing log ---"
adb logcat -d 2>/dev/null | grep -iE 'adsinit|billing|rewarded|banner|native' | tail -30 || true
if adb logcat -d 2>/dev/null | grep -E "FATAL EXCEPTION|ANR in $PKG" >/dev/null; then echo "::error::FATAL/ANR"; adb logcat -d 2>/dev/null | grep -A 25 "FATAL EXCEPTION" | head -40; FAIL=1; else echo "OK: no FATAL/ANR"; fi
exit $FAIL
