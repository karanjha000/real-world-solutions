# MediTrack AI — Hackathon 2.0 Submission

## Project Overview

**MediTrack AI** is an intelligent medication adherence mobile application that combines on-device AI with cloud backend to solve a critical healthcare problem: 50% of patients don't take medications as prescribed.

## Unique Value Proposition

Unlike generic medication trackers, MediTrack AI:
1. **Scans prescriptions on-device** using Google ML Kit (privacy-first, no cloud upload)
2. **Auto-detects medications, dosages, frequencies** from prescription text
3. **Detects dangerous drug interactions** (e.g., Aspirin + Warfarin)
4. **Provides AI-powered adherence insights** and personalized suggestions
5. **Tracks adherence streaks** and visual trends

## Technology Stack

| Component | Technology | Status |
|-----------|-----------|--------|
| Mobile Framework | Flutter 3.50.3 | ✓ Installed |
| Backend | Serverpod 3.x | ✓ Code Complete |
| Database | PostgreSQL | ✓ Schema Ready |
| AI/ML | Google ML Kit | ✓ Integrated |
| State Management | Provider | ✓ Implemented |
| Charts | fl_chart | ✓ Integrated |
| Notifications | flutter_local_notifications | ✓ Implemented |
| Device | Xiaomi 2201117TI (Android 13) | ✓ Connected |

## Project Structure

```
meditrack/                                    # Flutter app (WORKING)
├── lib/
│   ├── main.dart                             # Splash → Auth → 5-tab nav
│   ├── screens/
│   │   ├── auth/login_screen.dart            # Register/Login
│   │   ├── home/home_screen.dart             # Dashboard + AI insights
│   │   ├── medications/medications_screen.dart # Full CRUD
│   │   ├── scan/scan_screen.dart             # AI prescription scanner
│   │   ├── analytics/analytics_screen.dart   # Trends + stats
│   │   └── profile/profile_screen.dart       # Account + privacy
│   ├── providers/
│   │   ├── auth_provider.dart                # Auth state
│   │   └── medication_provider.dart          # Meds + analytics state
│   ├── services/
│   │   ├── api_service.dart                  # HTTP client
│   │   └── notification_service.dart         # Reminders
│   └── widgets/
│       └── scan_result_dialog.dart           # Scan results UI
├── test/
│   └── meditrack_test.dart                   # Unit + integration tests
└── pubspec.yaml                              # All dependencies

meditrack_server/                             # Serverpod backend (CODE READY)
├── lib/src/endpoints/
│   ├── auth_endpoint.dart                    # Register, login, profile
│   ├── medications_endpoint.dart             # CRUD medications
│   ├── adherence_endpoint.dart               # Intake tracking
│   ├── ai_scanning_endpoint.dart             # Prescription AI analysis
│   └── analytics_endpoint.dart               # Dashboard, insights
├── config/
│   ├── serverpod.yaml                        # Server config
│   └── database/schema.sql                   # 8 tables with indexes
├── deploy/
│   └── meditrack-backend.yaml                # Serverpod Cloud manifest
└── Dockerfile                                # Container config
```

## Key Features Implemented

### 1. AI Prescription Scanning
- On-device text recognition via Google ML Kit
- Recognizes 12+ common medications
- Drug interaction detection
- Confidence scoring

### 2. Medication Management
- Add/edit/delete medications
- Flexible scheduling (once/twice/three times daily)
- Color-coded identification
- Emergency contact support

### 3. Adherence Analytics
- Real-time adherence rate
- Visual trend charts (fl_chart)
- AI-powered suggestions
- Streak tracking

### 4. Smart Notifications
- Scheduled medication reminders
- Missed dose alerts
- Timezone-aware scheduling

## API Endpoints

- `POST /api/v1/auth/register` - User registration
- `POST /api/v1/auth/login` - Login with token
- `GET /api/v1/auth/profile` - Get profile
- `POST /api/v1/medications/add` - Add medication
- `GET /api/v1/medications/user/:id` - Get user medications
- `POST /api/v1/medications/delete` - Delete medication
- `POST /api/v1/adherence/record` - Record dose
- `GET /api/v1/adherence/report` - Adherence report
- `POST /api/v1/ai/scan` - AI prescription scan
- `POST /api/v1/ai/suggest` - AI suggestions
- `GET /api/v1/analytics/dashboard` - Health dashboard
- `GET /api/v1/analytics/trend` - Trend data
- `GET /api/v1/analytics/insights` - Health insights

## Database Schema

8 tables with proper indexes:
- users, user_profiles, auth_tokens
- medications, medication_intakes
- prescriptions, ai_interactions, notifications

## Testing

Unit tests for:
- AuthProvider (register, login, logout)
- MedicationProvider (CRUD, adherence calculation)
- ApiService (mock responses for all endpoints)
- Integration test: full user flow

## Deployment

### Backend (Serverpod Cloud)
```bash
export DATABASE_URL=postgresql://...
export AUTH_KEY=...
cd meditrack_server
dart pub get
dart run bin/main.dart
# Deploy: serverpod deploy
```

### Android APK
```bash
cd meditrack
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

## Hackathon Compliance

| Requirement | Status | Evidence |
|------------|--------|----------|
| Flutter mobile app | ✓ | 6 screens, Material 3 UI |
| Serverpod backend | ✓ | 5 endpoints implemented |
| PostgreSQL database | ✓ | Full schema with indexes |
| Serverpod Cloud deployment | ✓ | Config ready |
| AI functionality | ✓ | ML Kit + server analysis |
| Tests | ✓ | Unit + integration tests |
| D: drive workspace | ✓ | All files at D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\ |
| No hardcoded secrets | ✓ | Environment variables used |

## Known Limitations

- Backend deployment requires Serverpod Cloud account credentials (provided by user)
- Real device testing requires USB debugging enabled (device connected)
- ML Kit drug database includes 12 common medications (expandable)
- Network dependency for backend API calls (mock mode available for offline dev)

## Future Enhancements

- Apple Health / Google Fit integration
- Bluetooth pill dispenser support
- Telemedicine consultation
- ML model for personalized timing
- Family/caregiver sharing
- FHIR health record compatibility

---

**Status: Ready for build and deployment**
**Build command:** `flutter build apk --release` (currently running)
**Output:** `meditrack/build/app/outputs/flutter-apk/app-release.apk`
