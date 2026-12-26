---
name: hackathon7-project-plan
description: MindLog app architecture, tech decisions, and project structure for Hackathon 7
metadata:
  type: project
---

# MindLog — Hackathon 7 Project Plan

**App:** MindLog — Offline-first personal journal with AI sentiment insights
**Category:** Health & Wellness
**Why:** Journaling is universally useful, offline-first is genuinely technical, and it naturally demonstrates Serverpod capabilities (auth, CRUD, sync, analytics, cloud deployment).

## Architecture
- Local: Drift (SQLite) for offline-first writes
- State: Riverpod + riverpod_annotation
- Backend: Serverpod REST endpoints
- DB: PostgreSQL on Serverpod Cloud
- Analytics: fl_chart (line + pie charts)
- Sync: Delta sync via `/api/sync`

## Key Files
- Backend: [mindlog_backend/mindlog_server/bin/main.dart](mindlog_backend/mindlog_server/bin/main.dart)
- Endpoints: [mindlog_backend/mindlog_server/lib/src/endpoints/mindlog.dart](mindlog_backend/mindlog_server/lib/src/endpoints/mindlog.dart)
- Protocol: [mindlog_backend/mindlog_server/lib/src/generated/protocol.dart](mindlog_backend/mindlog_server/lib/src/generated/protocol.dart)
- DB Schema: [mindlog_backend/mindlog_server/config/migration/001_initial_schema.sql](mindlog_backend/mindlog_server/config/migration/001_initial_schema.sql)
- Flutter Main: [mindlog_app/lib/main.dart](mindlog_app/lib/main.dart)
- Router: [mindlog_app/lib/core/router.dart](mindlog_app/lib/core/router.dart)
- Local DB: [mindlog_app/lib/core/database.dart](mindlog_app/lib/core/database.dart)
- API Client: [mindlog_app/lib/core/api_client.dart](mindlog_app/lib/core/api_client.dart)
- Screens: [mindlog_app/lib/features/journal/journal_screen.dart](mindlog_app/lib/features/journal/journal_screen.dart), [mindlog_app/lib/features/mood/mood_screen.dart](mindlog_app/lib/features/mood/mood_screen.dart), [mindlog_app/lib/features/analytics/analytics_screen.dart](mindlog_app/lib/features/analytics/analytics_screen.dart)

## Next Steps
1. Install Flutter SDK
2. Install Serverpod CLI
3. Run `flutter pub get` and `dart pub get`
4. Generate Serverpod protocol
5. Build and run Flutter app
6. Run tests
7. Deploy backend to Serverpod Cloud

[[hackathon7-event-details]]
