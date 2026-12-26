# DishDecide - Setup and Deployment Guide

## Prerequisites

1. **Flutter SDK** (>=3.24.0) — install from https://docs.flutter.dev/get-started/install
2. **Dart SDK** (>=3.6.0) — comes with Flutter
3. **PostgreSQL** (>=14) — install from https://www.postgresql.org/download/
4. **Serverpod CLI** — `dart pub global activate serverpod_cli`

## Step 1: Database Setup

```bash
# Create PostgreSQL database
psql -U postgres
CREATE DATABASE dishdecide;
\c dishdecide
```

## Step 2: Backend Setup

```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_server

# Install dependencies
dart pub get

# Set environment variables (Windows PowerShell)
$env:DB_HOST="localhost"
$env:DB_PORT="5432"
$env:DB_NAME="dishdecide"
$env:DB_USER="postgres"
$env:DB_PASSWORD="your_password"

# Run server (auto-creates tables and seeds data)
dart run bin/server.dart
```

Server starts on http://localhost:8080

## Step 3: Flutter Setup

```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_client

# Install dependencies
flutter pub get

# Update API URL in lib/core/api/api_client.dart if needed
# For Android emulator: http://10.0.2.2:8080
# For real device: http://YOUR_PC_IP:8080

# Run app
flutter run
```

## Step 4: Testing

### Test Backend API
```bash
# In a new terminal, test the analyzeImage endpoint
curl -X POST http://localhost:8080/dishdecide/analyzeImage \
  -H "Content-Type: application/json" \
  -d '{\"userId\":\"test\",\"imageBytes\":[255,100,50,200,150,30]}'
```

### Test Database
```bash
psql -U postgres -d dishdecide -c "SELECT COUNT(*) FROM ingredients;"
psql -U postgres -d dishdecide -c "SELECT COUNT(*) FROM recipes;"
```

Expected: 35 ingredients, 18 recipes

## Step 5: Serverpod Cloud Deployment

1. Install Serverpod CLI:
   ```bash
   dart pub global activate serverpod_cli
   ```

2. Create a project on https://cloud.serverpod.io

3. Deploy:
   ```bash
   cd dishdecide_server
   serverpod deploy
   ```

4. Set environment variables in Serverpod Cloud dashboard:
   - `DB_HOST` — your database host
   - `DB_NAME` — dishdecide
   - `DB_USER` — postgres
   - `DB_PASSWORD` — your password

## Step 6: Update Flutter App for Production

In `dishdecide_client/lib/core/api/api_client.dart`, update `_baseUrl`:
```dart
static const String _baseUrl = 'https://your-serverpod-cloud-url.com';
```

## Running Tests

```bash
# Flutter client tests
cd dishdecide_client
flutter test

# Server tests (requires PostgreSQL)
cd dishdecide_server
dart test
```

## Troubleshooting

**"Connection refused" on backend start:**
- Ensure PostgreSQL is running
- Check DB credentials in environment variables

**Flutter can't connect to backend:**
- Use your machine's IP address, not localhost (for physical device)
- Ensure firewall allows port 8080

**Serverpod deploy fails:**
- Ensure you're logged in: `serverpod login`
- Check project name matches in serverpod.yaml

## Project Structure

```
HACKATHON 4/
├── PROJECT.md              # Project plan
├── README.md               # This file
├── dishdecide_server/      # Serverpod backend
│   ├── bin/server.dart              # Server entry
│   ├── lib/
│   │   ├── protocol.dart            # API models
│   │   └── src/
│   │       ├── database/
│   │       │   └── database_connection.dart
│   │       └── endpoints/
│   │           ├── dishdecide_endpoints.dart
│   │           └── dishdecide_endpoints.g.dart
│   ├── pubspec.yaml
│   ├── serverpod.yaml
│   └── Dockerfile
└── dishdecide_client/      # Flutter mobile app
    ├── lib/
    │   ├── main.dart
    │   ├── core/
    │   │   ├── api/
    │   │   │   ├── api_client.dart
    │   │   │   └── dishdecide_service.dart
    │   │   └── models/
    │   │       └── models.dart
    │   └── ui/
    │       ├── themes/app_theme.dart
    │       └── screens/
    │           ├── home_screen.dart
    │           ├── camera_screen.dart
    │           ├── pantry_screen.dart
    │           ├── meal_plan_screen.dart
    │           ├── search_screen.dart
    │           ├── recipe_detail_screen.dart
    │           └── recipe_results_screen.dart
    └── pubspec.yaml
```
