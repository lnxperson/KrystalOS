@echo off
title OpenFlow - YouTube Tablet Modus
echo [OpenFlow] Wecke Handy auf und konfiguriere Display...
"C:\Users\moham\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s 10AF1A1UH7001UZ shell input keyevent 224
"C:\Users\moham\AppData\Local\Android\Sdk\platform-tools\adb.exe" -s 10AF1A1UH7001UZ shell wm dismiss-keyguard

echo [OpenFlow] Starte YouTube im nahtlosen Desktop-Modus...
"C:\Users\moham\.gemini\antigravity\scratch\scrcpy-win64-v5.0.1\scrcpy.exe" -s 10AF1A1UH7001UZ --new-display=1440x900/180 -x --no-vd-system-decorations --start-app=com.google.android.youtube --window-title="OpenFlow - YouTube (DeX Mode)" --stay-awake
pause
