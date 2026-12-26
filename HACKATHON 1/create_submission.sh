#!/bin/bash
# RouteMate - Final Submission Package Creator
# Creates a zip with all project files for submission

PROJECT_DIR="d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1"
OUTPUT_ZIP="d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1/routemate_submission.zip"

echo "============================================"
echo "  RouteMate - Creating Submission Package"
echo "============================================"
echo ""

cd "$PROJECT_DIR"

# Remove build artifacts and temp files
rm -rf .dart_tool
rm -rf .idea
rm -rf routemate_flutter/.dart_tool
rm -rf routemate_flutter/build
rm -rf routemate_flutter/android/.gradle
rm -rf routemate_flutter/android/app/.cxx
rm -rf temp_template flutter_template

# Create submission zip
zip -r "$OUTPUT_ZIP" \
    README.md \
    DEPLOYMENT.md \
    SUBMISSION.md \
    PROJECT_SUMMARY.md \
    CHANGELOG.md \
    COMPLETE_DOCUMENTATION.md \
    FINAL_STATUS.md \
    VERIFICATION.md \
    FINAL_EXECUTION.md \
    build_complete.bat \
    build_and_test.bat \
    build_and_test.sh \
    verify.bat \
    run_server.sh \
    setup_flutter.bat \
    emergency_build.bat \
    routemate_flutter/ \
    routemate_server/ \
    2>/dev/null

echo ""
echo "============================================"
echo "  SUBMISSION PACKAGE CREATED"
echo "============================================"
echo "Location: $OUTPUT_ZIP"
echo ""
