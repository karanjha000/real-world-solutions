# MindLog — Hackathon 2.0 Submission

## Project Summary
**MindLog** is an offline-first personal journaling application that helps users track their daily thoughts and moods. A Serverpod backend synchronizes data and computes sentiment analytics, surfacing emotional patterns through an intuitive analytics dashboard.

## Problem
Most journaling apps require constant connectivity and don't help users understand their emotional patterns over time. People need to capture thoughts quickly (while offline) and still get meaningful insights from their data.

## Solution
MindLog combines offline-first journaling with a Serverpod-powered analytics engine. Users write entries and log moods completely offline. When connectivity returns, a background sync pushes data to Serverpod, where sentiment analysis aggregates emotional trends. The analytics dashboard reveals mood patterns, streaks, and personalized insights.

## How Serverpod Powers This App
1. **Authentication** — Serverpod handles user sign-up/sign-in with secure token-based auth.
2. **Database** — PostgreSQL on Serverpod Cloud stores all journal entries, mood logs, and analytics results.
3. **REST APIs** — Endpoints for CRUD on entries, mood logging, sentiment trends, insights, and delta sync.
4. **Real-time Sync** — Background sync API pushes/pulls changes between local SQLite and the server.
5. **Cloud Deployment** — Backend runs on Serverpod Cloud with Docker containerization.

## Architecture
```
┌─────────────────────────────────────────────┐
│              Flutter Mobile App             │
│  ┌─────────────┐  ┌──────────────────────┐  │
│  │  Drift DB   │  │   Riverpod State     │  │
│  │  (Local)    │  │   Management         │  │
│  └─────────────┘  └──────────────────────┘  │
│         │                   │                │
│    Offline write      Sync background        │
└─────────│───────────────────│────────────────┘
          │                   │
          ▼                   ▼
┌──────────────────────────────────────────────┐
│          Serverpod Backend (Cloud)           │
│  ┌─────────┐ ┌─────────┐ ┌───────────────┐  │
│  │ Journal │ │  Mood   │ │  Analytics    │  │
│  │ Endpoint│ │Endpoint │ │   Endpoint    │  │
│  └────┬────┘ └────┬────┘ └──────┬────────┘  │
│       └────────────┴─────────────┘           │
│              PostgreSQL (Serverpod Cloud)    │
└──────────────────────────────────────────────┘
```

## Features
- Sign up / Sign in with email
- Write journal entries with mood tagging
- Log moods with intensity (1–10) and notes
- View mood history and streak tracking
- Analytics dashboard with line chart (mood trend), pie chart (mood distribution)
- AI-generated insights (improving trend, best time of day, suggestions)
- Offline-first: all data persists locally and syncs when online
- Delta sync with server to minimize data transfer

## Screens
1. **Sign In / Sign Up** — Authentication flow
2. **Journal** — List of past entries with mood indicators, plus compose new entries
3. **Mood Tracker** — Quick mood check-in with 6 mood types and intensity slider
4. **Insights** — Analytics dashboard with charts and AI-generated insights

## Tech Stack
| Layer | Technology |
|-------|-----------|
| Frontend | Flutter 3.x, Dart 3.x |
| State Management | Riverpod |
| Navigation | go_router |
| Local Database | Drift (SQLite) |
| Charts | fl_chart |
| Backend | Serverpod |
| API | Serverpod REST endpoints |
| Database | PostgreSQL (Serverpod Cloud) |
| Deployment | Serverpod Cloud, Docker |
| Auth | Serverpod built-in authentication |

## Folder Structure
```
mindlog_app/                    # Flutter mobile app
├── lib/
│   ├── main.dart
│   ├── core/
│   │   ├── router.dart          # GoRouter configuration
│   │   ├── database.dart        # Drift local DB
│   │   └── api_client.dart      # Serverpod API client
│   └── features/
│       ├── auth/
│       │   ├── auth_providers.dart
│       │   ├── signin_screen.dart
│       │   └── signup_screen.dart
│       ├── journal/
│       │   ├── journal_screen.dart
│       │   └── journal_providers.dart
│       ├── mood/
│       │   └── mood_screen.dart
│       └── analytics/
│           └── analytics_screen.dart
├── pubspec.yaml
├── test/
│   └── app_test.dart
└── android/, ios/, assets/

mindlog_backend/
└── mindlog_server/              # Serverpod backend
    ├── bin/main.dart            # Server entry point
    ├── lib/src/
    │   ├── generated/
    │   │   └── protocol.dart    # Generated protocol
    │   ├── endpoints/
    │   │   └── mindlog.dart     # API endpoints
    │   └── protocol.yaml        # Protocol definition
    ├── config/
    │   ├── config.json
    │   └── migration/
    │       ├── 001_initial_schema.sql
    │       └── 002_add_analytics.sql
    ├── pubspec.yaml
    ├── Dockerfile
    ├── deploy.sh / deploy.bat
    └── test/
        └── backend_test.dart
```

## Serverpod Endpoints
| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/api/journal/entries` | GET | Fetch user's journal entries |
| `/api/journal/entries` | POST | Create new journal entry |
| `/api/mood/history` | GET | Fetch mood history |
| `/api/mood/log` | POST | Log a new mood |
| `/api/analytics/trends` | GET | Sentiment trends by period |
| `/api/analytics/insights` | GET | AI-generated insights |
| `/api/sync` | POST | Delta sync (pull/push changes) |

## Database Schema
**journal_entries**: id, user_id, content, created_at, updated_at, tags, mood, synced
**mood_logs**: id, user_id, mood, intensity, note, logged_at, synced
**users**: id, email, name, created_at, last_active
**sync_metadata**: user_id, last_sync, device_id

## Testing
- Flutter widget tests: App launch, sign-in flow, mood tracker, analytics display
- Backend unit tests: Protocol serialization, JSON round-trip for JournalEntry, MoodLog, SentimentTrend
- Run backend tests: `dart test` in mindlog_server directory
- Run Flutter tests: `flutter test` in mindlog_app directory

## Deployment
1. Build backend: `dart pub get && dart run serverpod generate`
2. Deploy: `serverpod cloud deploy --project mindlog-hackathon --environment dev`
3. Configure PostgreSQL on Serverpod Cloud
4. Run database migrations from `config/migration/`
5. Build Flutter app: `flutter build apk` (Android) / `flutter build ios` (iOS)

## API Documentation

### POST /api/auth/signup
Register a new user account.

### POST /api/auth/signin
Authenticate and receive access token.

### GET /api/journal/entries?userId={id}
Returns all journal entries for a user.

### POST /api/journal/entries
Creates a new journal entry. Body: `{ userId, content, mood, tags }`

### GET /api/mood/history?userId={id}&limit={n}
Returns mood logs for a user.

### POST /api/mood/log
Logs a new mood. Body: `{ userId, mood, intensity, note }`

### GET /api/analytics/trends?userId={id}&period={day|week|month}
Returns sentiment trend data.

### GET /api/analytics/insights?userId={id}
Returns personalized insights.

### POST /api/sync
Delta sync. Body: `{ userId, lastSync }` Returns all changes since lastSync.

## Video Demo Script (for submission)
1. Show app launch → sign-in flow
2. Write a journal entry with mood tag
3. Log a mood with intensity
4. Show journal list with mood indicators
5. Navigate to Analytics → show trend chart, pie chart, insights
6. Show offline capability (airplane mode) → write entry
7. Go online → sync to server
8. Brief mention of Serverpod Cloud deployment

## Judging Alignment
- **Technical Excellence**: Flutter + Serverpod + PostgreSQL + Cloud deployment ✅
- **Innovation**: Offline-first journaling + sentiment analytics is a novel combination ✅
- **Usability**: Clean Material 3 UI, intuitive flows ✅
- **Completeness**: Full-stack app with auth, CRUD, sync, analytics, tests ✅
- **Serverpod Integration**: Multiple endpoints, database, authentication, cloud deployment ✅

## Known Limitations & Future Work
- AI insights are rule-based (could integrate LLM API for deeper analysis)
- Photo attachments in journal entries
- Push notifications for mood reminders
- Social sharing of insights
- Multi-device sync with conflict resolution
- Export journal entries (PDF, markdown)
