@echo off
chcp 65001 >nul
echo ============================================
echo   RouteMate - Hackathon Launch Script
echo ============================================
echo.

echo [1/4] Checking Flutter installation...
where flutter >nul 2>nul
if errorlevel 1 (
    echo ERROR: Flutter not found in PATH
    echo Please add Flutter SDK to PATH and try again
    pause
    exit /b 1
)
echo Flutter found:
flutter --version
echo.

echo [2/4] Installing Flutter dependencies...
cd /d "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter"
flutter pub get
if errorlevel 1 (
    echo ERROR: flutter pub get failed
    pause
    exit /b 1
)
echo.

echo [3/4] Running Flutter analyze...
flutter analyze
if errorlevel 1 (
    echo WARNING: Analyze found issues
) else (
    echo Analyze passed!
)
echo.

echo [4/4] Running Flutter tests...
flutter test
if errorlevel 1 (
    echo WARNING: Some tests failed
) else (
    echo All tests passed!
)
echo.

echo ============================================
echo   Building APK...
echo ============================================
flutter build apk --release
if errorlevel 1 (
    echo ERROR: Build failed
    pause
    exit /b 1
)

echo.
echo ============================================
echo   BUILD SUCCESSFUL!
echo ============================================
echo APK location: d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter\build\app\outputs\flutter-apk\app-release.apk
echo.
pause
