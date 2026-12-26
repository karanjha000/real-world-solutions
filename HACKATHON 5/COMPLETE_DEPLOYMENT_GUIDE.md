# SonicCart - Complete Deployment Guide

## Prerequisites

1. Flutter SDK installed at `/d/HACKATHON/flutter_sdk`
2. Dart SDK 3.6.0+
3. Serverpod CLI: `dart pub global activate serverpod_cli`
4. PostgreSQL database (local or cloud)
5. Android SDK for APK building

## Step 1: Backend Server (Local Testing)

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server

# Install dependencies
dart pub get

# Start server
dart run bin/main.dart --port 8080
```

Server runs at http://localhost:8080

### Verify Server
```bash
curl http://localhost:8080/health
# Expected: {"status":"ok","service":"soniccart","timestamp":"..."}
```

### Test API Endpoints
```bash
# Get soundscapes
curl "http://localhost:8080/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50"

# Create soundscape
curl -X POST "http://localhost:8080/api/soundscapes/create" \
  -H "Content-Type: application/json" \
  -d '{"userId":1,"latitude":26.2124,"longitude":78.1778,"label":"music","confidence":0.95,"decibelLevel":65.0,"durationSeconds":12.0,"tags":["music","cultural"]}'

# Upvote
curl -X POST "http://localhost:8080/api/soundscapes/1/upvote"

# Analytics
curl "http://localhost:8080/api/analytics/labels"
```

## Step 2: Flutter App (Local Testing)

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter

# Get dependencies
flutter pub get

# Run on connected device
flutter run

# Or run on Windows desktop
flutter run -d windows
```

## Step 3: Build Release APK

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter

# Build release APK
flutter build apk --release

# Output location:
# build/app/outputs/flutter-apk/app-release.apk
```

### Install on Device
```bash
# Connect Android device via USB
flutter devices

# Install APK
flutter install

# Or manually:
adb install build/app/outputs/flutter-apk/app-release.apk
```

## Step 4: Database Setup

### Local PostgreSQL
```bash
# Create database
createdb soniccart

# Run migrations
psql -d soniccart -f migrations/001_initial_schema.sql
```

### Serverpod Cloud Database
1. Create project in Serverpod Cloud
2. Database is automatically provisioned
3. Run migrations via Serverpod CLI or psql

## Step 5: Deploy to Serverpod Cloud

### Option A: Using Serverpod CLI
```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server

# Login
serverpod login

# Generate protocol
serverpod generate

# Deploy
serverpod deploy
```

### Option B: Using Docker
```bash
# Build image
docker build -t soniccart-server ./soniccart_server

# Run container
docker run -p 8080:8080 soniccart-server

# Or use docker-compose
docker-compose up -d
```

### Option C: Using serverpod.yaml
The `serverpod.yaml` file is already configured with:
- Project name: soniccart
- Environment: production
- Port: 8080
- Health check: /health
- Instance scaling: 1-3

Deploy with:
```bash
serverpod deploy --config serverpod.yaml
```

## Step 6: Update Flutter App for Production

After deploying to Serverpod Cloud, update the API URL in `api_service.dart`:

```dart
static const String baseUrl = 'https://your-project.serverpod.cloud';
```

Then rebuild:
```bash
flutter build apk --release
```

## Step 7: Final Testing

### Backend Tests
```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server

# Run unit tests
dart test test/soniccart_server_test.dart

# Run API tests
dart test test/test_server_api.dart
```

### Flutter Tests
```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter

# Static analysis
flutter analyze

# Run widget tests
flutter test

# Build and install
flutter build apk --release
flutter install
```

## Step 8: Submit to Hackathon

1. Ensure all tests pass
2. APK is built and tested on device
3. Backend is deployed to Serverpod Cloud
4. Documentation is complete
5. Submit via hackathon portal

## Troubleshooting

### Gradle Issues
- Clean build: `flutter clean`
- Delete Gradle cache: `rm -rf ~/.gradle/caches/`
- Update Gradle wrapper: Edit `android/gradle/wrapper/gradle-wrapper.properties`

### Server Issues
- Check port availability: `netstat -ano | findstr :8080`
- Verify database connection
- Check firewall settings

### Flutter Issues
- Verify Flutter installation: `flutter doctor`
- Update dependencies: `flutter pub upgrade`
- Clean build: `flutter clean && flutter pub get`

## Environment Variables

### Backend (.env)
```
SERVER_HOST=0.0.0.0
SERVER_PORT=8080
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=soniccart
DATABASE_USER=postgres
DATABASE_PASSWORD=your_password
```

### Flutter (build-time)
```bash
flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080
flutter run --dart-define=SERVER_URL=https://your-project.serverpod.cloud
```

## Monitoring

### Health Check
```bash
curl http://localhost:8080/health
```

### Logs
```bash
# Server logs
cd soniccart_server
dart run bin/main.dart 2>&1 | tee server.log

# Flutter logs
flutter run --verbose 2>&1 | tee flutter.log
```

### Performance
- API response time: < 200ms
- Database queries: < 50ms
- App startup: < 3 seconds
- Map rendering: < 500ms for 100 markers

## Security

- Input validation on all endpoints
- SQL injection prevention (parameterized queries)
- CORS enabled for cross-origin requests
- Rate limiting ready (implement in production)

## Support

For issues or questions:
- Check documentation in `/d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 5/`
- Review API documentation: API_DOCUMENTATION.md
- Review test plan: TEST_PLAN.md
- Review deployment report: DEPLOYMENT_REPORT.md
