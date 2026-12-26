# RouteMate - Carbon-Aware Ride Sharing

[![Flutter](https://img.shields.io/badge/Flutter-3.x-blue)](https://flutter.dev)
[![Serverpod](https://img.shields.io/badge/Serverpod-3.x-green)](https://serverpod.dev)

RouteMate is a smart ride-sharing application that connects commuters with similar routes, reducing carbon emissions by optimizing shared journeys. Built for Flutter Hackathon 2.0 - Flutter Gwalior.

## 🎯 Problem Solved

Daily commuters often drive alone, wasting fuel and increasing carbon emissions. Existing ride-sharing apps are complex and focus on long-distance trips. RouteMate solves this by:

- Matching riders with **similar daily routes** (office, college, etc.)
- Showing **real-time carbon footprint savings**
- Simple, focused UI for quick route matching
- **Serverpod-powered** real-time backend

## ✨ Key Features

### For Riders
- **Smart Route Matching**: Find riders going the same way
- **Carbon Impact Tracking**: See your environmental contribution
- **Real-time Updates**: Live ride status and notifications
- **Easy Booking**: One-tap ride request and confirmation

### For Drivers
- **Route Publishing**: Share your daily commute
- **Rider Management**: Accept/decline ride requests
- **Earnings Dashboard**: Track savings from ride-sharing
- **Rating System**: Build trust through reviews

## 🛠️ Tech Stack

### Frontend (Flutter)
- **Flutter 3.x** - Cross-platform mobile app
- **Provider** - State management
- **Google Maps API** - Route visualization
- **Material Design 3** - Modern UI

### Backend (Serverpod)
- **Serverpod 3.x** - Backend framework
- **PostgreSQL** - Database
- **Dart** - Server-side logic
- **REST API** - Communication layer

### Deployment
- **Serverpod Cloud** - Backend hosting
- **Android APK** - Mobile distribution

## 📱 Screens

1. **Splash Screen** - App branding
2. **Onboarding** - Feature introduction
3. **Login/Register** - User authentication
4. **Home** - Dashboard with ride options
5. **Routes** - Browse available routes
6. **Matches** - View route matches
7. **Add Route** - Publish new route
8. **Ride Requests** - Manage incoming requests
9. **Profile** - User settings and stats

## 🚀 Getting Started

### Prerequisites
- Flutter SDK 3.x
- Dart SDK 3.x
- Serverpod CLI
- PostgreSQL (for local development)

### Installation

1. **Clone the repository**
```bash
git clone <repository-url>
cd routemate
```

2. **Install Flutter dependencies**
```bash
cd routemate_flutter
flutter pub get
```

3. **Install backend dependencies**
```bash
cd ../routemate_server
dart pub get
```

4. **Configure backend**
```bash
cp config/serverpod.yaml.example config/serverpod.yaml
# Edit with your database credentials
```

5. **Run migrations**
```bash
dart bin/main.dart migrate up
```

6. **Start backend server**
```bash
dart bin/main.dart
```

7. **Run Flutter app**
```bash
cd ../routemate_flutter
flutter run
```

## 🏗️ Project Structure

```
routemate/
├── routemate_flutter/          # Flutter mobile app
│   ├── lib/
│   │   ├── main.dart
│   │   └── src/
│   │       ├── screens/        # UI screens
│   │       ├── providers/      # State management
│   │       ├── services/       # API & utilities
│   │       └── widgets/        # Reusable components
│   └── android/                # Android platform code
├── routemate_server/           # Serverpod backend
│   ├── lib/
│   │   ├── src/
│   │   │   ├── generated/      # Generated protocol code
│   │   │   ├── endpoints/      # API endpoints
│   │   │   └── model/          # Data models
│   │   └── main.dart
│   ├── config/
│   │   └── serverpod.yaml      # Server configuration
│   └── migrations/             # Database migrations
└── documentation/              # Project docs
```

## 🌱 Environmental Impact

RouteMate helps reduce carbon emissions by:
- **Reducing single-occupancy vehicles**
- **Optimizing route efficiency**
- **Encouraging shared transportation**
- **Tracking and rewarding eco-friendly choices**

**Estimated Impact**: If 10 users share rides daily, we save ~4.5 tons of CO2 per year.

## 🔐 Security & Privacy

- Secure authentication via Serverpod
- Encrypted API communications
- Privacy-first design (no unnecessary data collection)
- GDPR compliant

## 📊 Database Schema

### Users
- User ID, email, name, phone
- Profile picture, rating
- Created/updated timestamps

### Routes
- Route ID, user ID (driver)
- Origin, destination, waypoints
- Schedule (days, time)
- Available seats, price
- Status (active/completed)

### RideRequests
- Request ID, route ID, rider ID
- Status (pending/accepted/rejected)
- Timestamps

### Ratings
- Rating ID, route ID, user ID
- Score, review text
- Timestamps

## 🧪 Testing

```bash
# Flutter tests
flutter test

# Backend tests
dart test
```

## 📦 Building

### Android APK
```bash
cd routemate_flutter
flutter build apk --release
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### Backend Deployment
```bash
cd routemate_server
serverpod deploy
```

## 🤝 Contributing

This project was built for Flutter Hackathon 2.0. Contributions welcome!

## 📄 License

MIT License - see LICENSE file for details

## 👨‍💻 Team

Built with ❤️ by the RouteMate team for Flutter Gwalior Hackathon 2.0

## 🙏 Acknowledgments

- Flutter Gwalior Meetup Group
- Serverpod Team
- Hackathon organizers and mentors

---

**Hackathon**: Flutter 2.0 - Gwalior
**Date**: December 20-26, 2026
**Submission Deadline**: December 26, 2026
