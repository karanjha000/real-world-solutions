@echo off
REM Memory-optimized APK build script
set JAVA_OPTS=-Xmx1536m -XX:MaxMetaspaceSize=256m -XX:+UseG1GC -XX:MaxGCPauseMillis=200
cd /d "%~dp0"
call flutter build apk --debug
echo.
echo Build completed. Check build\app\outputs\flutter-apk\ for APK file.
pause
