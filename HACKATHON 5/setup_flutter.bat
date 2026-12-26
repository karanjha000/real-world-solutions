@echo off
cd /d "%~dp0"
REM Create Flutter project using the downloaded SDK
echo Creating Flutter project...
/d/HACKATHON/flutter_sdk/bin/flutter create soniccart_flutter --platforms android,ios
echo Flutter project created successfully.
pause
