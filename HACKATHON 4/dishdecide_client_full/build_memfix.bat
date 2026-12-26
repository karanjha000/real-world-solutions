@echo off
REM Memory-optimized build for DishDecide
REM 1. Stop all Gradle daemons (free page file)
REM 2. Clean Gradle caches
REM 3. Build with --no-daemon and minimal heap

echo [1/3] Stopping Gradle daemons...
cd /d "%~dp0android"
call gradlew --stop --no-daemon >nul 2>&1
timeout /t 3 /nobreak >nul

echo [2/3] Cleaning caches...
rd /s /q "C:\Users\LENOVO\.gradle\caches\build-cache-1" 2>nul
rd /s /q "C:\Users\LENOVO\.gradle\caches\modules-2\files-2.1" 2>nul

echo [3/3] Building with minimal memory...
set JAVA_TOOL_OPTIONS=-Xmx384m -XX:MaxMetaspaceSize=128m -XX:+UseSerialGC -XX:-UseG1GC
set _JAVA_OPTIONS=-Xmx384m
set GRADLE_OPTS=-Xmx384m -Dorg.gradle.daemon=false -Dfile.encoding=UTF-8

cd /d "%~dp0"
"D:\flutter_sdk\flutter\bin\flutter.bat" build apk --release --no-tree-shake-icons --no-daemon -Dorg.gradle.daemon=false 2>&1

echo.
echo Done. Check build\app\outputs\flutter-apk\
pause
