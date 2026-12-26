# MindLog
Offline-first personal journaling with AI sentiment insights. Built with Flutter + Serverpod.

## Quick Start

### Backend (Serverpod)
```bash
cd mindlog_backend/mindlog_server
dart pub get
dart run serverpod generate
dart run bin/main.dart
```

### Frontend (Flutter)
```bash
cd mindlog_app
flutter pub get
flutter run
```

## Features
- Journal entries with mood tagging
- Mood tracker with intensity slider
- Analytics dashboard (trends, distribution, insights)
- Offline-first with background sync
- Serverpod Cloud backend
