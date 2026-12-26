@echo off
REM DishDecide - Memory-optimized build script
REM Sets environment variables to reduce memory usage during Flutter/Gradle build

echo Setting low-memory build environment...

REM Limit Gradle JVM heap to 768MB
set GRADLE_OPTS=-Xmx768m -XX:MaxMetaspaceSize=192m -Dfile.encoding=UTF-8

REM Limit Dart VM heap
set DART_VM_OPTIONS=--old_gen_heap_size=512

REM Limit Flutter tool memory
set FLUTTER_BUILD_MEMORY=768m

echo.
echo Building DishDecide APK (release)...
echo.

cd /d "%~dp0"

"D:\flutter_sdk\flutter\bin\flutter.bat" build apk --release --no-tree-shake-icons %*

echo.
echo Build complete. Check build\app\outputs\flutter-apk\ for the APK.
pause
