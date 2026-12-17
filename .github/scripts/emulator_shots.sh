#!/usr/bin/env bash
# Встановлює APK на емулятор, запускає застосунок, вводить 200 і 15 %, натискає «Розрахувати»
# і знімає скріншоти через adb screencap
set -x
mkdir -p shots
PKG=ua.pkng.percentcalculator

shot() { adb exec-out screencap -p > "shots/$1.png"; }

# центр елемента за його resource-id (з дампу uiautomator)
center() {
  adb shell uiautomator dump /sdcard/ui.xml >/dev/null
  adb pull /sdcard/ui.xml shots/ui.xml >/dev/null
  b=$(grep -o "resource-id=\"$PKG:id/$1\"[^>]*bounds=\"[^\"]*\"" shots/ui.xml | grep -o 'bounds="[^"]*"' | grep -o '[0-9]\+')
  set -- $b
  echo "$(( ($1 + $3) / 2 )) $(( ($2 + $4) / 2 ))"
}

adb install -r app/build/outputs/apk/debug/app-debug.apk
adb shell am start -n $PKG/.MainActivity
sleep 6
shot 01_started

adb shell input tap $(center editNumber); adb shell input text 200
adb shell input tap $(center editPercent); adb shell input text 15
adb shell input keyevent 111   # сховати клавіатуру
sleep 1
shot 02_entered
adb shell input tap $(center btnCalculate)
sleep 2
shot 03_result

# перевірка некоректного введення: порожнє друге поле
adb shell input tap $(center editPercent)
adb shell input keyevent KEYCODE_MOVE_END
for i in 1 2 3; do adb shell input keyevent KEYCODE_DEL; done
adb shell input keyevent 111
adb shell input tap $(center btnCalculate)
sleep 2
shot 04_error
adb shell uiautomator dump /sdcard/ui.xml >/dev/null; adb pull /sdcard/ui.xml shots/ui_final.xml >/dev/null
exit 0
