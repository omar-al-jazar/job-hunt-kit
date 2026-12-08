#!/bin/zsh
# Helper for Omar's spare Android phone (USB, adb) — used to apply through the Sabbar app.
# Usage: scripts/sabbar-phone.sh check | wake | shot <out.png> | ui <out.xml> | open-sabbar
case "$1" in
  check) adb devices | awk 'NR>1 && $2=="device"{print "connected: "$1; ok=1} END{if(!ok){print "no phone connected (or USB debugging not authorised)"; exit 1}}' ;;
  wake) adb shell input keyevent KEYCODE_WAKEUP && adb shell wm dismiss-keyguard && echo awake ;;
  shot) adb exec-out screencap -p > "$2" && sips -Z 700 "$2" >/dev/null && echo "$2" ;;
  ui) adb shell uiautomator dump /sdcard/ui.xml >/dev/null && adb pull /sdcard/ui.xml "$2" >/dev/null && echo "$2" ;;
  open-sabbar) adb shell monkey -p com.sabbar.seeker -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1 && echo opened ;;
  *) echo "usage: $0 check|wake|shot <png>|ui <xml>|open-sabbar"; exit 2 ;;
esac
