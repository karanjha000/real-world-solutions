# DishDecide — Deployment Guide

## 1. Fix System Memory (REQUIRED BEFORE BUILD)

The build fails with "VirtualAlloc failed 1455" because Windows paging file is too small.

**Fix:** Run as Administrator:
```
D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\fix_paging_file.ps1
```
Then RESTART your computer.

## 2. Build Flutter App

```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_client_full
D:\HACKATHON\flutter_sdk\bin\flutter.bat pub get
D:\HACKATHON\flutter_sdk\bin\flutter.bat build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`

## 3. Connect Physical Device (RECOMMENDED)

Enable Developer Options on your Android phone (tap Build Number 7 times).
Enable USB Debugging.
Connect via USB cable.

```bash
D:\HACKATHON\flutter_sdk\bin\flutter.bat devices
D:\HACKATHON\flutter_sdk\bin\flutter.bat run --release
```

## 4. Deploy Backend to Serverpod Cloud

### Option A: Serverpod Cloud (Recommended)
1. Sign up at https://cloud.serverpod.dev
2. Create a new project named `dishdecide`
3. Push the `dishdecide_server/` folder to a GitHub repo
4. Connect Serverpod Cloud to the repo
5. Set environment variables:
   - `DB_HOST` = your PostgreSQL host
   - `DB_PORT` = 5432
   - `DB_NAME` = dishdecide
   - `DB_USER` = postgres
   - `DB_PASSWORD` = your password
6. Deploy

### Option B: Run Locally with PostgreSQL
```bash
# Install PostgreSQL 17
# Create database
psql -U postgres -c "CREATE DATABASE dishdecide;"
psql -U postgres -d dishdecide -f dishdecide_server/schema.sql

# Start server
cd dishdecide_server
dart pub get
dart run bin/server.dart
```

## 5. Connect App to Backend

In `lib/core/api/api_client.dart`, change:
```dart
static const String baseUrl = 'https://your-serverpod-cloud-url.com';
```

## 6. Demo Without Backend

The app runs entirely in demo mode when the backend is unreachable.
No server needed for the hackathon presentation.

## Database Schema

See `dishdecide_server/schema.sql` for full PostgreSQL schema.
Tables: ingredients, recipes, user_ingredients (pantry), meal_plans,
user_recipes (favorites), grocery_lists.

## Verification Checklist

- [ ] Flutter app builds and installs on device
- [ ] Camera screen opens and can take photos
- [ ] AI analysis returns ingredient list
- [ ] Recipe suggestions display with match percentages
- [ ] Pantry shows virtual ingredients
- [ ] Meal planner displays week calendar
- [ ] Backend deploys to Serverpod Cloud
- [ ] PostgreSQL schema created
- [ ] API calls work (check with Postman/curl)
