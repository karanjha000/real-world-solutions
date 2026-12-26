# MediTrack AI — Project Index

## Workspace
Root: `D:\HACKATHON\HACKATHON 2`

## Projects

### meditrack/ — Flutter Mobile App (Active Build)
Path: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\meditrack\`
Status: Building release APK

**Dart Files (13):**
- lib/main.dart
- lib/providers/auth_provider.dart
- lib/providers/medication_provider.dart
- lib/screens/home/home_screen.dart
- lib/screens/auth/login_screen.dart
- lib/screens/medications/medications_screen.dart
- lib/screens/scan/scan_screen.dart
- lib/screens/analytics/analytics_screen.dart
- lib/screens/profile/profile_screen.dart
- lib/services/api_service.dart
- lib/services/notification_service.dart
- lib/widgets/scan_result_dialog.dart
- lib/models/ (3 model files)

**Test Files (2):**
- test/meditrack_test.dart
- test/widget_test.dart

**Config:**
- pubspec.yaml
- README.md
- SUBMISSION.md
- DEPLOYMENT.md

### meditrack_server/ — Serverpod Backend
Path: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\meditrack_server\`
Status: Code complete, ready for deployment

**Dart Files (5 endpoints):**
- lib/src/endpoints/auth_endpoint.dart
- lib/src/endpoints/medications_endpoint.dart
- lib/src/endpoints/adherence_endpoint.dart
- lib/src/endpoints/ai_scanning_endpoint.dart
- lib/src/endpoints/analytics_endpoint.dart

**Config:**
- config/serverpod.yaml
- config/database/schema.sql
- deploy/meditrack-backend.yaml
- bin/main.dart

### Shared Memory
Path: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\SHARED MEMORY\MediTrackAI\`
Content: Project research, diagrams, technical docs

## Build Artifacts (Expected)
```
meditrack/build/app/outputs/flutter-apk/app-release.apk
```

## Deployment Targets
- Backend: Serverpod Cloud
- Android: Google Play / Direct APK
- All on D: drive
