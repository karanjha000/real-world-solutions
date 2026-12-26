# DishDecide — Quick Start Guide for Evaluators

## What You're Looking At

**DishDecide** is a Flutter mobile app that uses camera-based AI to identify ingredients and suggest recipes. It solves the daily "What's for dinner?" problem by eliminating manual ingredient entry.

## Project Structure

```
HACKATHON 4/
├── dishdecide_client_full/       ← Flutter mobile app (MAIN PROJECT)
│   ├── lib/                      ← All Dart source code
│   │   ├── main.dart             ← App entry point
│   │   ├── core/                 ← Core utilities (API client)
│   │   ├── features/             ← Feature modules
│   │   │   ├── home/             ← Home screen with recipe cards
│   │   │   ├── camera/           ← Camera + AI analysis
│   │   │   ├── pantry/           ← Virtual ingredient storage
│   │   │   ├── meal_planner/     ← Weekly calendar
│   │   │   ├── recipes/          ← Recipe detail view
│   │   │   └── search/           ← Recipe search
│   │   ├── models/               ← Data models
│   │   └── ui/                   ← Themes and widgets
│   ├── android/                  ← Android native config
│   ├── ios/                      ← iOS config
│   ├── pubspec.yaml              ← Dependencies
│   ├── README.md                 ← Project documentation
│   ├── DEPLOY.md                 ← Deployment instructions
│   └── build/                    ← APK output (after build)
│
├── dishdecide_server/            ← Serverpod backend
│   ├── lib/
│   │   ├── protocol.dart         ← API data models
│   │   ├── src/
│   │   │   ├── endpoints/        ← 13 REST API endpoints
│   │   │   │   └── dishdecide_endpoints.dart
│   │   │   ├── database/         ← PostgreSQL connection
│   │   │   │   └── database_connection.dart
│   │   │   └── grpc.dart
│   │   └── bin/server.dart       ← Server entry point
│   ├── protocol.yaml             ← API definition
│   ├── serverpod.yaml            ← Server configuration
│   └── pubspec.yaml              ← Server dependencies
│
├── SUBMISSION.md                 ← Complete project documentation
├── PRESENTATION.md               ← Slide deck / presentation
├── DEMO_SCRIPT.md                ← Demo flow and tips
└── fix_paging_file.ps1           ← Windows build fix (if needed)
```

## Quick Verification

### 1. Check Flutter Installation
```bash
D:\flutter_sdk\flutter\bin\flutter.bat --version
```
Expected: Flutter 3.27.4

### 2. Check Dependencies
```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_client_full
D:\flutter_sdk\flutter\bin\flutter.bat pub get
```

### 3. Run Demo Mode (No Backend Needed)
```bash
D:\flutter_sdk\flutter\bin\flutter.bat run
```
The app automatically falls back to demo mode with mock data.

### 4. Build APK (for device testing)
```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_client_full
D:\flutter_sdk\flutter\bin\flutter.bat build apk --release
```
Output: `build\app\outputs\flutter-apk\app-release.apk`

## Key Features to Demo

1. **Camera AI Detection** — Hero feature. Snap photo → AI identifies ingredients
2. **Recipe Matching** — Green/yellow/red color-coded match system
3. **Virtual Pantry** — Auto-sync from camera
4. **Meal Planner** — Weekly calendar with grocery list generation
5. **Search** — Find recipes by name or ingredient

## Tech Stack

- **Frontend:** Flutter 3.27.4, Dart 3.6.2
- **Backend:** Serverpod 2.5.0
- **Database:** PostgreSQL 17
- **Deployment:** Serverpod Cloud ready
- **Demo Mode:** Built-in mock API (no backend required)

## What Makes This Original

Unlike existing recipe apps:
1. **Camera-based AI** — No typing ingredients
2. **Instant matching** — See what you can cook RIGHT NOW
3. **All-in-one** — Detection + matching + planning + shopping

## Submission Checklist

- [x] Flutter app with 5-tab navigation
- [x] Serverpod backend (13 endpoints)
- [x] PostgreSQL schema (6 tables, 35 ingredients, 12 recipes)
- [x] Demo mode (no backend required for presentation)
- [x] Complete documentation
- [x] Presentation slides
- [x] Demo script
- [x] Deployment guide
- [x] Android APK build (requires memory fix, see DEPLOY.md)

## Contact

**Project:** DishDecide — AI-Powered Photo Meal Planner
**Hackathon:** Flutter Gwalior Hackathon 4
**Location:** D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\
