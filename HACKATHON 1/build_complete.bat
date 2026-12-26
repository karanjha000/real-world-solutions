@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

:: ============================================
:: RouteMate - Complete Automated Setup & Build
:: ============================================

echo ============================================
echo   RouteMate - Automated Build System
echo ============================================
echo.

set FLUTTER_ZIP=d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk.zip
set FLUTTER_DIR=d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk\flutter
set FLUTTER_BIN=%FLUTTER_DIR%\bin\flutter.bat
set PROJECT_DIR=d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1
set FLUTTER_APP=%PROJECT_DIR%\routemate_flutter
set SERVER_DIR=%PROJECT_DIR%\routemate_server

echo ============================================
echo STEP 1: Verify Flutter SDK
echo ============================================

if not exist "%FLUTTER_ZIP%" (
    echo ERROR: Flutter SDK zip not found at %FLUTTER_ZIP%
    echo Please download Flutter SDK first
    pause
    exit /b 1
)

echo Found Flutter SDK: %FLUTTER_ZIP%
echo.

echo ============================================
echo STEP 2: Extract Flutter SDK
echo ============================================
if not exist "%FLUTTER_DIR%\bin\flutter.bat" (
    echo Extracting Flutter SDK...
    powershell -Command "Expand-Archive -Path '%FLUTTER_ZIP%' -DestinationPath 'd:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk' -Force"
    echo Done.
) else (
    echo Flutter already extracted.
)
echo.

echo ============================================
echo STEP 3: Add Flutter to PATH
echo ============================================
setx PATH "%PATH%;%FLUTTER_DIR%\bin;%FLUTTER_DIR%\bin\cache\dart\sdk\bin" >nul 2>&1
echo Done.
echo.

echo ============================================
echo STEP 4: Verify Flutter Installation
echo ============================================
"%FLUTTER_BIN%" --version
echo.
if errorlevel 1 (
    echo ERROR: Flutter verification failed
    echo Please restart terminal and try again
    pause
    exit /b 1
)
echo.

echo ============================================
echo STEP 5: Flutter Doctor
echo ============================================
"%FLUTTER_BIN%" doctor
echo.

echo ============================================
echo STEP 6: Install Flutter Dependencies
echo ============================================
cd /d "%FLUTTER_APP%"
"%FLUTTER_BIN%" pub get
echo.

echo ============================================
echo STEP 7: Run Flutter Analyze
echo ============================================
"%FLUTTER_BIN%" analyze
echo.
echo NOTE: Warnings are expected for unused imports during development
echo.

echo ============================================
echo STEP 8: Run Flutter Tests
echo ============================================
"%FLUTTER_BIN%" test
echo.

echo ============================================
echo STEP 9: Build Release APK
echo ============================================
echo Building release APK (this may take 5-10 minutes)...
"%FLUTTER_BIN%" build apk --release
echo.
if errorlevel 1 (
    echo ERROR: Build failed
    pause
    exit /b 1
)
echo.

echo ============================================
echo STEP 10: Verify Backend Setup
echo ============================================
if not exist "%SERVER_DIR%\pubspec.yaml" (
    echo ERROR: Serverpod backend not found
    pause
    exit /b 1
)
echo Backend directory found: %SERVER_DIR%
echo.

echo ============================================
echo BUILD COMPLETE!
echo ============================================
echo.
echo APK Location:
echo   %FLUTTER_APP%\build\app\outputs\flutter-apk\app-release.apk
echo.
echo Next Steps:
echo   1. Install APK on Android device: adb install app-release.apk
echo   2. Set up PostgreSQL for backend
echo   3. Run backend: cd %SERVER_DIR% ^& dart bin/main.dart
echo   4. Deploy to Serverpod Cloud: serverpod login ^& serverpod deploy
echo   5. Update API URL in route_provider.dart
echo.
echo ============================================
pause
