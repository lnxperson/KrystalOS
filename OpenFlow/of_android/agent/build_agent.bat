@echo off
set JAVAC="C:\Program Files\Microsoft\jdk-17.0.20.101-hotspot\bin\javac.exe"
set D8="C:\Users\moham\AppData\Local\Android\Sdk\build-tools\34.0.0\d8.bat"
set ANDROID_JAR="C:\Users\moham\AppData\Local\Android\Sdk\platforms\android-34\android.jar"

if not exist classes mkdir classes

echo [OpenFlow] Compiling OpenFlowAgent.java...
%JAVAC% -cp %ANDROID_JAR% -d classes src\com\openflow\agent\OpenFlowAgent.java
if %ERRORLEVEL% NEQ 0 (
    echo [OpenFlow] Java Compilation failed!
    exit /b %ERRORLEVEL%
)

echo [OpenFlow] Generating DEX bytecode with d8...
call %D8% --output . classes\com\openflow\agent\OpenFlowAgent*.class
if exist classes.dex move /y classes.dex openflow-agent.dex >nul

echo [OpenFlow] openflow-agent.dex generated successfully!
