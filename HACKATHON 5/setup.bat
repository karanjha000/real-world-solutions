@echo off
echo ========================================
echo SonicCart Setup Script
echo ========================================
echo.

cd /d "%~dp0"

echo [1/5] Setting up Flutter environment...
set PATH=/d/HACKATHON/flutter_sdk/bin:%PATH%

echo [2/5] Creating Flutter project structure...
if not exist "soniccart_flutter\lib" mkdir "soniccart_flutter\lib"
if not exist "soniccart_flutter\lib\models" mkdir "soniccart_flutter\lib\models"
if not exist "soniccart_flutter\lib\screens" mkdir "soniccart_flutter\lib\screens"
if not exist "soniccart_flutter\lib\services" mkdir "soniccart_flutter\lib\services"
if not exist "soniccart_flutter\lib\widgets" mkdir "soniccart_flutter\lib\widgets"

echo [3/5] Checking Flutter dependencies...
cd soniccart_flutter
call flutter pub get
cd ..

echo [4/5] Server setup complete (requires manual deployment to Serverpod Cloud)
echo.
echo [5/5] Setup complete!
echo.
echo Next steps:
echo 1. cd soniccart_server
echo 2. serverpod deploy
echo 3. Update SERVER_URL in api_service.dart
echo 4. Run flutter app: flutter run
echo.
pause
