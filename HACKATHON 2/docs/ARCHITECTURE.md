# MediTrack AI — Architecture Document

## System Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                         Flutter Mobile App                       │
│  ┌──────────┬──────────┬──────────┬──────────┬──────────┐       │
│  │   Home   │  Meds    │   Scan   │ Analytics│ Profile  │       │
│  └────┬─────┴────┬─────┴────┬─────┴────┬─────┴────┬─────┘       │
│       │          │          │          │          │              │
│  ┌────┴──────────┴──────────┴──────────┴──────────┴─────┐       │
│  │              Provider Layer (State Management)        │       │
│  │  AuthProvider  │  MedicationProvider  │  Notification │       │
│  └────┬───────────┴──────────────────────┴──────────────┘       │
│       │                                                          │
│  ┌────┴──────────────────────────────────────────────┐           │
│  │           ApiService (HTTP Client)                 │           │
│  └────┬──────────────────────────────────────────────┘           │
└────────┼──────────────────────────────────────────────────────────┘
         │ HTTPS (JSON)
         │
┌────────┼──────────────────────────────────────────────────────────┐
│        ▼       Serverpod Backend (Dart)                          │
│  ┌──────────────────────────────────────────────┐                │
│  │  AuthEndpoint    │ Register, Login, Profile   │                │
│  │  MedicationsEndpoint │ CRUD operations        │                │
│  │  AdherenceEndpoint  │ Intake tracking         │                │
│  │  AIScanningEndpoint │ Prescription AI         │                │
│  │  AnalyticsEndpoint  │ Dashboard, insights     │                │
│  └────────────────┬─────────────────────────────┘                │
│                   │                                              │
│  ┌────────────────┴─────────────────────────────┐                │
│  │          PostgreSQL Database                  │                │
│  │  users, medications, intakes, prescriptions, │                │
│  │  ai_interactions, notifications               │                │
│  └──────────────────────────────────────────────┘                │
└─────────────────────────────────────────────────────────────────┘
```

## AI Architecture

```
┌─────────────┐     ┌──────────────┐     ┌─────────────────┐
│  Camera/    │────▶│  Google ML   │────▶│  Serverpod AI   │
│  Gallery    │     │  Kit Text    │     │  Endpoint       │
│  Image      │     │  Recognition │     │  (drug detect,  │
│  Input      │     │  (on-device) │     │  interactions,  │
└─────────────┘     └──────────────┘     │  suggestions)   │
       │                                  └────────┬────────┘
       │                                              │
       ▼                                              ▼
┌─────────────┐                              ┌─────────────┐
│  Raw Text   │                              │  AI Results │
│  Display    │                              │  + Storage  │
└─────────────┘                              └─────────────┘
```

## Data Models

### User
- id, email, password_hash, name, age, phone, emergency_contact
- createdAt, updatedAt

### Medication
- id, userId, name, genericName, dosage, unit, form, frequency
- instructions, startDate, endDate, colorCode, reminderEnabled
- createdAt, updatedAt

### MedicationIntake
- id, medicationId, scheduledTime, actualTime, status (pending/taken/missed/skipped)
- notes, createdAt, updatedAt
- UNIQUE(medicationId, scheduledTime)

### Prescription
- id, userId, rawText, confidence, imageUrl, scannedAt, processed

### AIInteraction
- id, userId, interactionType, inputData, outputData, confidence, processingTimeMs

## Database Schema

8 tables with proper indexes on foreign keys and frequently queried columns.
See `config/database/schema.sql` for full DDL.

## Security

- Passwords: SHA-256 hashed with salt
- JWT tokens: 30-day expiry with refresh capability
- Sensitive config: Environment variables only
- No hardcoded secrets in client
- HTTPS enforced for all API calls

## Performance

- On-device ML reduces cloud calls
- Pagination on large queries
- Database indexes on foreign keys
- Cached auth tokens in SharedPreferences

## Scalability

- Serverpod auto-scales on Serverpod Cloud
- PostgreSQL connection pooling
- Stateless endpoints (no in-memory state)

## Testing Strategy

- Unit tests for providers
- Integration tests for full API flow
- Widget tests for UI screens
- Mock API service for offline development
