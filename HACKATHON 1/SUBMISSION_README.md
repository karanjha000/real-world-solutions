# RouteMate - Flutter Gwalior Hackathon 2.0

**A carbon-aware ride-sharing app built with Flutter + Serverpod**

---

## What's in this submission

- `routemate_flutter/` — Complete Flutter mobile application
- `routemate_server/` — Complete Serverpod backend
- Documentation files (README, DEPLOYMENT, SUBMISSION, VERIFICATION, etc.)
- Build scripts for Windows/Linux

---

## How to build the APK

### Prerequisites
- Flutter SDK 3.x installed
- Java JDK 17+
- Android SDK with API 34

### Build steps
```
cd routemate_flutter
flutter pub get
flutter analyze
flutter build apk --release
```

APK will be at: `routemate_flutter/build/app/outputs/flutter-apk/app-release.apk`

---

## How to run the backend

### Prerequisites
- Dart SDK 3.x
- PostgreSQL running locally or cloud
- Serverpod CLI: `dart pub global activate serverpod_cli`

### Setup
```
cd routemate_server
dart pub get
# Edit config/serverpod.yaml with your database credentials
dart bin/main.dart migrate up
dart bin/main.dart
```

Server runs at: `http://localhost:8080`

---

## How to deploy to Serverpod Cloud

See `DEPLOYMENT.md` for complete instructions.

Quick steps:
1. `serverpod login`
2. `serverpod create-cloud-deployment`
3. `serverpod deploy`

---

## Project features

- 10 fully implemented Flutter screens
- 12 Serverpod API endpoints
- Smart route matching algorithm (Haversine + time overlap)
- Carbon footprint tracking
- Demo mode (works without backend)
- Complete database schema with migrations
- Production-ready backend architecture

---

## Tech Stack

**Frontend:** Flutter 3.x, Provider, HTTP, SharedPreferences, Geolocator
**Backend:** Serverpod 3.x, PostgreSQL, Dart
**Deployment:** Serverpod Cloud

---

## Known Issues

APK build requires network access to Maven Central (`repo.maven.apache.org`). If build fails with DNS errors, ensure your machine has internet connectivity and DNS resolution working.

---

## Hackathon

**Event:** Flutter Gwalior 2.0
**Date:** December 20-26, 2026
**Submission Deadline:** December 26, 2026

---

Built with dedication for Flutter Gwalior Hackathon 2.0
