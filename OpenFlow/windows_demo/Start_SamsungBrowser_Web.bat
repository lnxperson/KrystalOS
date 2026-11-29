@echo off
title OpenFlow - YouTube Desktop Web (Samsung Browser)
echo [OpenFlow] Wecke Handy auf...
"C:\Users\moham\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s 10AF1A1UH7001UZ shell input keyevent 224
"C:\Users\moham\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s 10AF1A1UH7001UZ shell wm dismiss-keyguard

echo [OpenFlow] Oeffne YouTube im Samsung Browser...
"C:\Users\moham\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s 10AF1A1UH7001UZ shell am start -a android.intent.action.VIEW -d https://www.youtube.com com.sec.android.app.sbrowser

echo [OpenFlow] Starte Fenster...
"C:\Users\moham\.gemini\antigravity\scratch\scrcpy-win64-v5.0.1\scrcpy.exe" -s 10AF1A1UH7001UZ --new-display=1600x900/180 -x --no-vd-system-decorations --window-title="OpenFlow - YouTube Desktop Web" --stay-awake
pause
