# MindLog — Flutter Hackathon 2.0

## Overview
Offline-first personal journaling app with AI sentiment insights.
Users write journal entries and log moods on-device. A Serverpod backend
syncs data, computes sentiment analytics, and surfaces emotional patterns.

## Tech Stack
- **Flutter** (client, offline-first with drift + Riverpod)
- **Serverpod** (backend, auth, database, sync, analytics)
- **Serverpod Cloud** (deployment)

## Folder Structure
```
HACKATHON 7/
├── mindlog_backend/        # Serverpod project
│   └── mindlog_server/
│       ├── lib/
│       │   ├── src/
│       │   │   ├── generated/    # Serverpod generated code
│       │   │   └── endpoints/    # API endpoints
│       │   └── main.dart
│       └── pubspec.yaml
└── mindlog_app/            # Flutter project
    └── lib/
        ├── core/
        ├── features/
        │   ├── auth/
        │   ├── journal/
        │   ├── mood/
        │   └── analytics/
        └── main.dart
```

## Key Serverpod Endpoints
- `auth.signUp / signIn / signOut`
- `journal.createEntry / getEntries / updateEntry / deleteEntry`
- `mood.logMood / getMoodHistory`
- `analytics.getSentimentTrends / getMoodCalendar / getInsights`
- `sync.pullChanges / pushChanges` (delta sync)

## Hackathon Compliance
- Flutter mobile app ✅
- Serverpod backend ✅
- Serverpod database ✅
- Serverpod Cloud deployment ✅
