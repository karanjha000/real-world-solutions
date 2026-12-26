@echo off
setlocal enabledelayedexpansion

echo ============================================
echo   RouteMate - Post-Download Setup
echo ============================================
echo.

set FLUTTER_DIR=d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk\flutter
set PROJECT_DIR=d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1

echo [Step 1] Extracting Flutter SDK...
powershell -Command "Expand-Archive -Path 'd:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk.zip' -DestinationPath 'd:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk' -Force"
echo Done.
echo.

echo [Step 2] Adding Flutter to PATH...
setx PATH "%PATH%;%FLUTTER_DIR%\bin;%FLUTTER_DIR%\bin\cache\dart\sdk\bin"
echo Done.
echo.

echo [Step 3] Refreshing environment...
call refreshenv.cmd 2>nul || echo Please restart terminal for PATH changes
echo.

echo [Step 4] Verifying Flutter installation...
"%FLUTTER_DIR%\bin\flutter.bat" --version
echo.

echo [Step 5] Installing Flutter dependencies...
cd /d "%PROJECT_DIR%\routemate_flutter"
"%FLUTTER_DIR%\bin\flutter.bat" pub get
echo.

echo [Step 6] Running Flutter analyze...
"%FLUTTER_DIR%\bin\flutter.bat" analyze
echo.

echo [Step 7] Running tests...
"%FLUTTER_DIR%\bin\flutter.bat" test
echo.

echo [Step 8] Building release APK...
"%FLUTTER_DIR%\bin\flutter.bat" build apk --release
echo.

echo ============================================
echo   SETUP COMPLETE
echo ============================================
echo.
echo APK Location: %PROJECT_DIR%\routemate_flutter\build\app\outputs\flutter-apk\app-release.apk
echo.
pause
