# MediTrack AI — Smart Medication Adherence

**Built for Flutter Hackathon 2.0**

AI-powered medication adherence app using on-device Google ML Kit for prescription scanning and Serverpod backend for data management.

## Quick Start

```bash
cd meditrack
flutter pub get
flutter run
```

## Build Release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Backend

```bash
cd ../meditrack_server
dart pub get
dart run bin/main.dart
```

## Project Structure

```
meditrack/
├── lib/
│   ├── main.dart                      # App entry
│   ├── screens/
│   │   ├── home/home_screen.dart      # Dashboard
│   │   ├── auth/login_screen.dart     # Login/Register
│   │   ├── medications/medications_screen.dart
│   │   ├── scan/scan_screen.dart      # AI Prescription Scanner
│   │   ├── analytics/analytics_screen.dart
│   │   └── profile/profile_screen.dart
│   ├── providers/
│   │   ├── auth_provider.dart
│   │   └── medication_provider.dart
│   ├── services/
│   │   ├── api_service.dart
│   │   └── notification_service.dart
│   └── widgets/
│       └── scan_result_dialog.dart
├── test/
│   └── meditrack_test.dart
└── pubspec.yaml

../meditrack_server/
├── lib/src/endpoints/    # 5 Serverpod endpoints
├── config/
│   ├── serverpod.yaml
│   └── database/schema.sql
└── deploy/
    └── meditrack-backend.yaml
```

## Tech Stack

- Flutter 3.50.3 (Material 3)
- Serverpod 3.x (backend)
- PostgreSQL (database)
- Google ML Kit (on-device AI)
- Provider (state management)
- fl_chart (analytics)

## Features

- AI Prescription Scanning (on-device)
- Medication Management (CRUD)
- Adherence Tracking & Analytics
- Drug Interaction Detection
- Smart Notifications
- Health Insights Dashboard

## Hackathon Compliance

- Flutter mobile app ✓
- Serverpod backend ✓
- PostgreSQL database ✓
- Serverpod Cloud deployment config ✓
- AI functionality ✓
- Tests ✓
- All files on D: drive ✓
