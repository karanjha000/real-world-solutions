# SonicCart Deployment Guide

## Prerequisites

1. Flutter SDK installed at `/d/HACKATHON/flutter_sdk`
2. Dart SDK (included with Flutter)
3. Serverpod CLI installed
4. PostgreSQL database (local or cloud)
5. Serverpod Cloud account

## Backend Deployment Steps

### 1. Initialize Serverpod Project

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server

# Create a new Serverpod project (if not already created)
serverpod create .

# Install dependencies
dart pub get
```

### 2. Configure Database

Edit `config/development.yaml`:

```yaml
database:
  host: localhost
  port: 5432
  database: soniccart
  username: postgres
  password: your_password
```

### 3. Run Migrations

```bash
# Run database migrations
dart bin/main.dart
```

The server will automatically create tables on startup via the migration runner.

### 4. Test Locally

```bash
# Start the server
dart bin/main.dart

# In another terminal, test the API
curl http://localhost:8080/api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=10&limit=50
```

### 5. Deploy to Serverpod Cloud

```bash
# Login to Serverpod Cloud
serverpod login

# Deploy
serverpod deploy
```

This will:
- Build the server
- Create database on Serverpod Cloud
- Deploy the API
- Provide a public URL

### 6. Update Flutter App Configuration

After deployment, update `soniccart_flutter/lib/services/api_service.dart`:

```dart
static const String baseUrl = 'https://your-project.serverpod.cloud';
```

## Flutter App Deployment

### Android

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter

# Build APK
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
```

### iOS

```bash
# Build iOS app
flutter build ios --release

# Output: build/ios/iphoneos/Runner.app
```

### Web

```bash
# Build web app
flutter build web

# Output: build/web/
```

## Testing

### Backend Tests

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server
dart test test/soniccart_server_test.dart
```

### Flutter Tests

```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter
flutter test
```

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

### Flutter (build flavors)

```bash
# Development
flutter run --dart-define=SERVER_URL=http://10.0.2.2:8080

# Production
flutter run --dart-define=SERVER_URL=https://your-project.serverpod.cloud
```

## Monitoring

After deployment, monitor your app at:
- Serverpod Cloud Dashboard
- Application logs
- Database metrics

## Troubleshooting

### Flutter SDK Not Found

Ensure Flutter SDK is at `/d/HACKATHON/flutter_sdk`:
```bash
ls /d/HACKATHON/flutter_sdk/bin/flutter
```

### Serverpod CLI Not Found

Install Serverpod CLI:
```bash
dart pub global activate serverpod_cli
```

### Database Connection Issues

1. Verify PostgreSQL is running
2. Check database credentials
3. Ensure firewall allows connections on port 5432

### Port Already in Use

Change the port in `bin/main.dart`:
```dart
await server.start(port: 8081);
```
