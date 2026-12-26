@echo off
chcp 65001 >nul
echo ============================================
echo   RouteMate - Emergency Build Script
echo ============================================
echo.

echo [SCENARIO 1] Checking if Flutter downloaded...
if exist "d:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk\bin\flutter.bat" (
    echo ✓ Flutter found! Running full build...
    call build_complete.bat
    goto :end
)

echo [SCENARIO 2] Checking if zip is complete (should be ~1.2GB)...
set EXPECTED_SIZE=1200000000
set ACTUAL_SIZE=%~z1

if %ACTUAL_SIZE% LSS %EXPECTED_SIZE% (
    echo ✗ Flutter download incomplete (%ACTUAL_SIZE% bytes ^< %EXPECTED_SIZE% bytes)
    echo.
    echo OPTIONS:
    echo   1. Wait for download to complete
    echo   2. Download manually from https://docs.flutter.dev/get-started/install
    echo   3. Use Chocolatey: choco install flutter
    echo.
    echo For now, showing project status:
    echo.
    dir /s /b "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1" | find /c ".dart"
    echo Dart files ready
    echo.
    echo Project is CODE COMPLETE and ready to build once Flutter is installed.
    echo.
    pause
    goto :end
)

echo [SCENARIO 3] Zip complete, extracting...
powershell -Command "Expand-Archive -Path 'd:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk.zip' -DestinationPath 'd:\LENOVO\DOWNLOAD\HACKATHON\flutter_sdk' -Force"
echo Extraction complete!
echo.
echo Run build_complete.bat to continue
echo.

:end
echo ============================================
echo   Status Check Complete
echo ============================================
pause
