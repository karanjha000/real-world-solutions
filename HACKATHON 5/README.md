# SonicCart - Urban Soundscape Mapper

A Flutter mobile application for recording, classifying, and exploring urban soundscapes on an interactive map.

## What is SonicCart?

SonicCart transforms how people discover cities through sound. Users record ambient sounds, the app classifies them using on-device intelligence, and plots them on a shared map. Others can explore which neighborhoods are loud, quiet, musical, or peaceful before visiting.

## Key Features

- **Interactive Sound Map**: Browse soundscapes on an OpenStreetMap-powered map with color-coded markers
- **Sound Recording**: Record 5-30 second audio clips with live decibel meter
- **AI Classification**: Simulated ML classification of 8 sound categories
- **Social Features**: Upvote and share soundscapes
- **Analytics Dashboard**: Pie chart breakdown of sound type distribution
- **Geolocation**: Auto-detect user location with permission handling
- **Offline Support**: Graceful fallback when server is unavailable

## Sound Categories

| Emoji | Category | Color |
|-------|----------|-------|
| 🌿 | Quiet Ambient | Teal |
| 🚗 | Street Noise | Red |
| 🎵 | Music | Purple |
| 🐦 | Nature / Birds | Green |
| 🏪 | Market Chaos | Yellow |
| 🕉️ | Religious Chants | Pink |
| 🏗️ | Construction | Gray |
| 💧 | Water Flow | Blue |

## Tech Stack

- **Frontend**: Flutter (Dart)
- **Backend**: Serverpod with Dart HTTP server
- **Database**: PostgreSQL (schema ready)
- **Deployment**: Serverpod Cloud
- **Maps**: flutter_map + OpenStreetMap
- **Location**: geolocator + permission_handler

## Quick Start

### Backend
```bash
cd soniccart_server
dart run bin/main.dart --port 8080
```

Server runs at http://localhost:8080

### Flutter App
```bash
cd soniccart_flutter
flutter pub get
flutter run
```

Or install the release APK:
```bash
flutter build apk --release
# APK at: build/app/outputs/flutter-apk/app-release.apk
```

## API Endpoints

- `GET /health` - Server health check
- `GET /api/soundscapes/nearby?lat={lat}&lng={lng}&radiusKm={km}&limit={n}` - Get soundscapes
- `POST /api/soundscapes/create` - Create new soundscape
- `POST /api/soundscapes/{id}/upvote` - Upvote a soundscape
- `GET /api/analytics/labels` - Get label distribution
- `POST /api/users/getOrCreate` - Get or create user

## Project Info

- **Event**: Flutter Hackathon 2.0 - Flutter Gwalior Community
- **Dates**: December 20-26, 2026
- **Prize Pool**: ₹50,000
- **Status**: Backend deployed and tested, APK building

## License

MIT License - Built for Flutter Hackathon 2.0
