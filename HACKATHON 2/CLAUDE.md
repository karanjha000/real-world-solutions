# MediTrack AI — Claude Code Instructions

## Project Overview

MediTrack AI is an AI-powered medication adherence app built for Flutter Hackathon 2.0.
Uses Flutter for mobile, Serverpod for backend, Google ML Kit for on-device AI.

## Workspace Rules

- Work exclusively in `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2`
- Do not access HACKATHON 1, 3-7
- All output on D: drive
- Do not hardcode secrets in Flutter client
- Use Environment variables for API keys and DB URLs

## Architecture

- `meditrack_flutter/` — Flutter mobile app
- `meditrack_server/` — Serverpod backend with 5 endpoints
- `test/` — Unit and integration tests
- `.github/workflows/` — CI/CD pipeline

## Running the App

Backend:
```bash
cd meditrack_server
dart pub get
# Set DATABASE_URL environment variable
dart run bin/main.dart
```

Flutter:
```bash
cd meditrack_flutter
flutter pub get
flutter run
```

## AI Features

- Prescription scanning via Google ML Kit (on-device, no cloud)
- Drug interaction detection
- Adherence pattern analysis
- Personalized suggestions

## Testing

```bash
flutter test                    # Flutter tests
dart test                       # Backend tests (if any)
```
