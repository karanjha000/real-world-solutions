# MediTrack AI — Deployment Guide

## Prerequisites

1. **Flutter SDK** — Installed at `D:/flutter` (v3.50.3)
2. **Android SDK** — Installed at `C:/Android/Sdk`
3. **Connected Device** — Xiaomi 2201117TI (Android 13, API 33)
4. **PostgreSQL Database** — Required for backend
5. **Serverpod CLI** — Required for deployment

## Step 1: Build Flutter App

```bash
cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 2/meditrack
flutter pub get
flutter build apk --release
```

Output: `D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 2/meditrack/build/app/outputs/flutter-apk/app-release.apk`

Install to device:
```bash
flutter install
# or
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Step 2: Set Up Database

```bash
# Create database
createdb meditrack

# Run schema
psql meditrack -f meditrack_server/config/database/schema.sql
```

## Step 3: Deploy Backend

```bash
cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 2/meditrack_server

# Set environment variables
export DATABASE_URL=postgresql://user:pass@host:5432/meditrack
export AUTH_KEY=your-secret-key-here

# Install dependencies
dart pub get

# Run locally for testing
dart run bin/main.dart

# Deploy to Serverpod Cloud
serverpod deploy
```

## Step 4: Configure Flutter App for Production

Update `meditrack/lib/services/api_service.dart`:
```dart
static const String _baseUrl = String.fromEnvironment(
  'API_BASE_URL',
  defaultValue: 'https://api.meditrackai.com',  // Your deployed backend
);
```

Build with environment variable:
```bash
flutter build apk --release --dart-define=API_BASE_URL=https://api.meditrackai.com
```

## Step 5: Deploy Flutter App

### Google Play Store
```bash
flutter build appbundle --release
# Upload to Google Play Console
```

### Direct APK
```bash
flutter build apk --release
# Share APK file directly
```

## Environment Variables

| Variable | Description | Example |
|----------|-------------|---------|
| `DATABASE_URL` | PostgreSQL connection string | `postgresql://user:pass@host:5432/meditrack` |
| `AUTH_KEY` | Serverpod auth key | `random-secret-key-here` |
| `API_BASE_URL` | Backend URL for Flutter | `https://api.meditrackai.com` |
| `PORT` | Server port (default 8080) | `8080` |

## Health Checks

Backend:
```bash
curl https://api.meditrackai.com/health
```

Expected response: `{"status": "ok"}`

## Monitoring

- Backend logs: `serverpod logs`
- Database: PostgreSQL monitoring
- Flutter app: `flutter logs`

## Troubleshooting

### Gradle build fails
```bash
cd android
./gradlew clean
cd ..
flutter clean
flutter pub get
flutter build apk --release
```

### Device not detected
```bash
adb devices
# Enable USB debugging on device
```

### Backend won't start
```bash
# Check database connection
psql $DATABASE_URL -c "SELECT 1"

# Check port availability
netstat -an | findstr :8080
```

## Project Location

All files are at: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\`

- Flutter app: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\meditrack\`
- Backend: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\meditrack_server\`
- Shared memory: `D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 2\SHARED MEMORY\MediTrackAI\`
