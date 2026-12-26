@echo off
REM RouteMate - Lightweight APK Build with Low Memory
REM This script kills Gradle daemons, sets low memory JVM args, and builds

echo Stopping all Gradle daemons...
cd /d "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter\android"
"d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk_git\bin\flutter.bat" --version 2>nul
echo.

echo Setting low-memory JVM environment...
set GRADLE_OPTS=-Xmx768m -XX:MaxMetaspaceSize=128m -XX:+UseSerialGC -Dkotlin.daemon.enabled=false -Dkotlin.compiler.execution.strategy=IN_PROCESS -Dorg.gradle.daemon=false
set JAVA_TOOL_OPTIONS=-Xmx768m -XX:MaxMetaspaceSize=128m -XX:+UseSerialGC -Dkotlin.daemon.enabled=false -Dkotlin.compiler.execution.strategy=IN_PROCESS

echo Building debug APK (lighter than release)...
cd /d "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter"
"d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk_git\bin\flutter.bat" build apk --debug 2>&1

echo.
echo Done. Check build output above.
pause
