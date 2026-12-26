@echo off
chcp 65001 >nul
echo ============================================
echo   VoiceLift Build Script
echo ============================================

set FLUTTER=D:\flutter_sdk\flutter\bin\flutter.bat
set PROJECT=D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON\ 3\voicelift\client

echo [1/4] Checking Flutter installation...
if exist "%FLUTTER%" (
    echo [OK] Flutter found at %FLUTTER%
) else (
    echo [ERROR] Flutter not found at %FLUTTER%
    echo Please install Flutter SDK first.
    pause
    exit /b 1
)

echo.
echo [2/4] Running Flutter doctor...
call "%FLUTTER%" doctor -v

echo.
echo [3/4] Getting dependencies...
cd /d "%PROJECT%"
call "%FLUTTER%" pub get

echo.
echo [4/4] Building release APK...
call "%FLUTTER%" build apk --release

echo.
echo ============================================
echo   Build Complete!
echo ============================================
echo Output: %PROJECT%\build\app\outputs\flutter-apk\app-release.apk
pause
