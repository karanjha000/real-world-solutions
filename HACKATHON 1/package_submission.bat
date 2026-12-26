@echo off
REM RouteMate - Create Final Submission Package
echo ============================================
echo   RouteMate - Creating Submission Package
echo ============================================
echo.

cd /d "d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1"

echo Creating routemate_submission.zip...
powershell Compress-Archive -Path README.md,DEPLOYMENT.md,SUBMISSION.md,VERIFICATION.md,FINAL_STATUS.md,COMPLETE_DOCUMENTATION.md,FINAL_SUBMISSION.md,SUBMISSION_README.md,CHANGELOG.md,build_complete.bat,build_and_test.bat,verify.bat,run_server.bat,setup_flutter.bat,emergency_build.bat,routemate_flutter\*.*,routemate_server\*.* -DestinationPath routemate_submission.zip -Force 2>nul

echo.
echo ============================================
echo   SUBMISSION PACKAGE CREATED
echo ============================================
echo Location: d:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 1\routemate_submission.zip
echo.
pause
