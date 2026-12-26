# SonicCart - Urban Soundscape Mapper
A Flutter app for recording, classifying, and exploring urban soundscapes on an interactive map.

## Tech Stack
- **Frontend**: Flutter (Dart)
- **Backend**: Serverpod with Dart HTTP server
- **Database**: PostgreSQL (via SQL migrations)
- **Deployment**: Serverpod Cloud + Docker
- **Maps**: flutter_map + OpenStreetMap
- **Location**: geolocator + permission_handler

## Project Structure
```
soniccart_flutter/     - Flutter mobile app
soniccart_server/      - Serverpod backend server
migrations/           - SQL database migrations
```

## Quick Start

### Backend
```bash
cd soniccart_server
dart pub get
dart run bin/main.dart
```

### Flutter App
```bash
cd soniccart_flutter
flutter pub get
flutter run
```

## Features
- Interactive map with soundscape markers
- Record and classify ambient sounds
- View sound statistics and analytics
- Upvote and share soundscapes

## Hackathon
Built for Flutter Hackathon 2.0 by Flutter Gwalior Community
