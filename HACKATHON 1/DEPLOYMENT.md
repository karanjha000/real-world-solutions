# RouteMate - Deployment Guide

## Step 1: Extract Flutter SDK

1. Download Flutter SDK from https://docs.flutter.dev/get-started/install
2. Extract to `d:/LENOVO/DOWNLOAD/HACKATHON/flutter_sdk/`
3. Add `d:/LENOVO/DOWNLOAD/HACKATHON/flutter_sdk/bin` to PATH

## Step 2: Set up PostgreSQL

1. Install PostgreSQL from https://www.postgresql.org/download/windows/
2. Create database: `CREATE DATABASE routemate;`
3. Create user with privileges

## Step 3: Backend Setup

```bash
cd d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1/routemate_server

# Install dependencies
dart pub get

# Generate protocol code
dart run serverpod tool generate

# Configure database in config/serverpod.yaml

# Run migrations
dart bin/main.dart migrate up

# Start development server
dart bin/main.dart
```

## Step 4: Frontend Setup

```bash
cd d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1/routemate_flutter

# Install dependencies
flutter pub get

# Run on device/emulator
flutter run
```

## Step 5: Serverpod Cloud Deployment

```bash
# Build for production
cd d:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON 1/routemate_server

# Create cloud deployment
serverpod create-cloud-deployment

# Deploy
serverpod deploy
```

## Step 6: Connect Flutter App to Backend

Update `routemate_flutter/lib/src/providers/route_provider.dart`:
```dart
static const _apiBaseUrl = 'https://your-project.cloud.serverpod.dev';
```

## Testing Checklist

- [ ] Flutter app runs without errors
- [ ] Backend starts on port 8080
- [ ] Database tables created
- [ ] User registration works
- [ ] User login works
- [ ] Route creation works
- [ ] Route matching returns results
- [ ] Ride request creation works
- [ ] Carbon stats calculation works
- [ ] Serverpod Cloud deployment succeeds
