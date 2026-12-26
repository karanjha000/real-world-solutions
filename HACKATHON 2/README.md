# MediTrack AI — Smart Medication Adherence

**Built for Flutter Hackathon 2.0**

MediTrack AI is an intelligent mobile application that helps patients manage their medications using AI-powered prescription scanning, smart scheduling, and adherence tracking. Built with Flutter and Serverpod backend deployed on Serverpod Cloud.

## The Problem

- 50% of patients don't take medications as prescribed
- Manual data entry from prescriptions is error-prone and time-consuming
- Poor adherence leads to ~125,000 deaths annually in the US alone
- Existing solutions are generic trackers without intelligence

## Our Solution

**Context-aware medication management with on-device AI:**

1. **AI Prescription Scanning**: Use Google ML Kit to scan prescriptions and auto-detect medications, dosages, frequencies
2. **Smart Adherence Tracking**: Track medication intake with intelligent scheduling and reminders
3. **Drug Interaction Detection**: AI-powered detection of dangerous drug combinations
4. **Personalized Insights**: Adaptive suggestions based on adherence patterns

## Technology Stack

| Component | Technology |
|-----------|-----------|
| Mobile Framework | Flutter 3.x |
| Backend | Serverpod 3.x |
| Database | PostgreSQL |
| AI/ML | Google ML Kit (on-device) |
| Notifications | flutter_local_notifications |
| State Management | Provider |
| Deployment | Serverpod Cloud |

## Project Structure

```
meditrack_flutter/                      # Flutter client
├── lib/
│   ├── main.dart                       # App entry with navigation
│   ├── screens/
│   │   ├── home/home_screen.dart       # Dashboard with adherence overview
│   │   ├── auth/login_screen.dart      # Login/Register with validation
│   │   ├── medications/medications_screen.dart  # Medication CRUD
│   │   ├── scan/scan_screen.dart       # AI prescription scanner
│   │   ├── analytics/analytics_screen.dart       # Health insights
│   │   └── profile/profile_screen.dart           # User profile
│   ├── providers/
│   │   ├── auth_provider.dart          # Authentication state
│   │   └── medication_provider.dart    # Medication & analytics state
│   ├── services/
│   │   ├── api_service.dart            # HTTP client (mock + real)
│   │   └── notification_service.dart   # Local notifications
│   └── widgets/
│       └── scan_result_dialog.dart     # AI scan results display

meditrack_server/                       # Serverpod backend
├── lib/src/
│   ├── protocol.dart                   # Endpoint registration
│   ├── endpoints/
│   │   ├── auth_endpoint.dart          # Register, login, profile
│   │   ├── medications_endpoint.dart   # CRUD medications
│   │   ├── adherence_endpoint.dart     # Intake recording, reports
│   │   ├── ai_scanning_endpoint.dart   # Prescription AI analysis
│   │   └── analytics_endpoint.dart     # Dashboard, insights, trends
├── config/
│   ├── serverpod.yaml                  # Server configuration
│   └── database/schema.sql             # PostgreSQL schema
├── deploy/
│   └── meditrack-backend.yaml          # Serverpod Cloud deployment
└── Dockerfile                          # Container config

test/
└── meditrack_test.dart                 # Unit & integration tests
```

## Setup Instructions

### Backend Setup

1. Install Serverpod CLI: `dart pub global activate serverpod_cli`
2. Navigate to backend: `cd meditrack_server`
3. Install dependencies: `dart pub get`
4. Set up PostgreSQL and run schema: `psql $DATABASE_URL -f config/database/schema.sql`
5. Start server: `dart run bin/main.dart`
6. Deploy to Serverpod Cloud: `serverpod deploy`

### Flutter Setup

1. Install Flutter 3.x SDK
2. Navigate to app: `cd meditrack_flutter`
3. Install dependencies: `flutter pub get`
4. Run app: `flutter run`
5. Build APK: `flutter build apk --release`
6. Build iOS: `flutter build ios --release`

## Key Features

### AI Prescription Scanning
- On-device text recognition via Google ML Kit (privacy-first)
- Recognizes 12+ common medications with dosages
- Drug interaction detection for known dangerous pairs
- Confidence scoring and manual verification option

### Smart Medication Management
- Add medications manually or via scan
- Flexible scheduling (once daily, twice daily, etc.)
- Color-coded medication identification
- Emergency contact support

### Adherence Analytics
- Real-time adherence rate calculation
- Visual trend charts
- AI-powered personalized suggestions
- Streak tracking for motivation

### Notifications
- Scheduled medication reminders
- Missed dose alerts
- Customizable notification preferences

## Hackathon Compliance

| Requirement | Status |
|------------|--------|
| Flutter mobile app | Implemented with 5 screens |
| Serverpod backend | 5 API endpoints |
| PostgreSQL database | Full schema with indexes |
| Serverpod Cloud deployment | Config provided |
| AI functionality | Google ML Kit + server-side analysis |
| Tests | Unit + integration tests |
| Documentation | Full README + code comments |
| D: drive workspace | All files on D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 2 |

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/v1/auth/register` | POST | User registration |
| `/api/v1/auth/login` | POST | User login with JWT token |
| `/api/v1/auth/profile` | GET | Get user profile |
| `/api/v1/medications/add` | POST | Add new medication |
| `/api/v1/medications/user/:id` | GET | Get user medications |
| `/api/v1/medications/delete` | POST | Delete medication |
| `/api/v1/adherence/record` | POST | Record dose taken |
| `/api/v1/adherence/report` | GET | Get adherence report |
| `/api/v1/ai/scan` | POST | AI prescription scanning |
| `/api/v1/ai/suggest` | POST | Get AI suggestions |
| `/api/v1/analytics/dashboard` | GET | Health dashboard |
| `/api/v1/analytics/trend` | GET | Adherence trend data |
| `/api/v1/analytics/insights` | GET | Health insights |

## Future Enhancements

- Apple Watch / Wear OS companion app
- Bluetooth pill dispenser integration
- Telemedicine consultation integration
- ML model for personalized dosage timing
- Family/caregiver sharing
- Insurance claim integration
- FHIR health record compatibility

## License

MIT License - Built for Flutter Hackathon 2.0

---

Built with Flutter + Serverpod + Google ML Kit
