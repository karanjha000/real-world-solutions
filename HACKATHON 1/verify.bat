@echo off
chcp 65001 >nul
echo ============================================
echo   RouteMate - Verification Script
echo ============================================
echo.

echo [Check 1] Flutter installation...
where flutter >nul 2>nul
if errorlevel 1 (
    echo ❌ Flutter NOT found in PATH
    echo    Add Flutter SDK bin folder to PATH
    goto :backend_check
) else (
    echo ✓ Flutter found
    flutter --version
)
echo.

:backend_check
echo [Check 2] Dart installation...
where dart >nul 2>nul
if errorlevel 1 (
    echo ❌ Dart NOT found
) else (
    echo ✓ Dart found
    dart --version
)
echo.

echo [Check 3] Project structure...
if exist "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter\lib\main.dart" (
    echo ✓ Flutter app entry point found
) else (
    echo ❌ Flutter app entry point missing
)

if exist "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_server\bin\main.dart" (
    echo ✓ Serverpod backend entry point found
) else (
    echo ❌ Serverpod backend entry point missing
)

if exist "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_server\migrations\001_initial.dart" (
    echo ✓ Database migrations found
) else (
    echo ❌ Database migrations missing
)
echo.

echo [Check 4] Source file count...
set count=0
for %%f in ("d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_flutter\lib\src\**\*.dart") do set /a count+=1
for %%f in ("d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_server\lib\src\**\*.dart") do set /a count+=1
echo ✓ Total source files: %count%
echo.

echo ============================================
echo   Verification Complete
echo ============================================
pause
