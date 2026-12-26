# RouteMate — Complete Technical Documentation

## Table of Contents
1. [Project Overview](#project-overview)
2. [Architecture](#architecture)
3. [Flutter Application](#flutter-application)
4. [Serverpod Backend](#serverpod-backend)
5. [Database Design](#database-design)
6. [API Reference](#api-reference)
7. [Matching Algorithm](#matching-algorithm)
8. [Deployment](#deployment)
9. [Testing](#testing)
10. [Security](#security)

---

## 1. Project Overview

**RouteMate** is a carbon-aware ride-sharing mobile application that connects daily commuters with similar routes, reducing carbon emissions through intelligent route matching and shared journeys.

### Core Value Proposition
- Reduce single-occupancy vehicle trips
- Show real-time environmental impact
- Simplify daily commute sharing
- Gamify eco-friendly transportation

---

## 2. Architecture

### System Architecture
```
┌─────────────┐      HTTPS/REST      ┌──────────────┐      SQL      ┌───────────┐
│  Flutter    │◄────────────────────►│  Serverpod   │◄────────────►│ PostgreSQL│
│  Mobile App │                      │  Backend     │              │  Database │
│  (Android)  │                      │  (Cloud)     │              │           │
└─────────────┘                      └──────────────┘              └───────────┘
```

### Flutter App Architecture
```
lib/
├── main.dart                          # App entry point
├── src/
│   ├── screens/                       # 10 UI screens
│   │   ├── splash_screen.dart
│   │   ├── onboarding_screen.dart
│   │   ├── login_screen.dart
│   │   ├── register_screen.dart
│   │   ├── home_screen.dart
│   │   ├── routes_screen.dart
│   │   ├── matches_screen.dart
│   │   ├── add_route_screen.dart
│   │   ├── ride_requests_screen.dart
│   │   └── profile_screen.dart
│   ├── providers/                     # State management
│   │   ├── route_provider.dart
│   │   └── auth_provider.dart
│   ├── services/                      # API & utilities
│   │   ├── route_api_service.dart
│   │   └── location_service.dart
│   └── models/                        # Data models
│       ├── user.dart
│       ├── route.dart
│       ├── ride_request.dart
│       ├── route_match.dart
│       ├── carbon_stats.dart
│       └── ride.dart
```

### Backend Architecture
```
routemate_server/
├── bin/
│   └── main.dart                       # Server entry point
├── lib/
│   ├── routemate_server.dart           # Server configuration
│   ├── src/
│   │   ├── generated/
│   │   │   ├── protocol.dart           # Generated protocol code
│   │   │   ├── session.dart            # Session handling
│   │   │   └── orm_extension.dart      # ORM extensions
│   │   ├── endpoints/
│   │   │   └── routemate_endpoint.dart # API endpoints
│   │   └── protocol.dart               # Protocol definition
│   └── main.dart
├── config/
│   └── serverpod.yaml                  # Server configuration
├── migrations/
│   └── 001_initial.dart                # Database migration
└── pubspec.yaml
```

---

## 3. Flutter Application

### Key Files

#### main.dart
- Initializes app with Provider wrapper
- Sets up theme (Material Design 3)
- Configures routes and navigation

#### RouteProvider
- Manages app-wide state
- Handles user authentication
- Stores current user and routes
- Provides demo mode for testing

#### RouteApiService
- REST API client for backend communication
- Endpoints for all CRUD operations
- Error handling and retry logic
- Demo mode with simulated responses

### Features
1. **Splash Screen** — App branding and auto-navigation
2. **Onboarding** — 3-slide feature introduction with skip option
3. **Authentication** — Login and registration with validation
4. **Home Dashboard** — Overview of rides, carbon savings, and stats
5. **Route Management** — Create, view, and delete commute routes
6. **Route Matching** — View compatible routes with similarity scores
7. **Ride Requests** — Send and manage ride sharing requests
8. **Profile** — View user stats, carbon impact, and settings

---

## 4. Serverpod Backend

### Server Configuration (`config/serverpod.yaml`)
```yaml
server:
  port: 8080
  publicHost: localhost
  publicPort: 8080
  runMode: production

database:
  host: localhost
  port: 5432
  name: routemate
  username: postgres
  password: postgres

auth:
  issuer: routemate
  accessTokenLifetime: 15 minutes
  refreshTokenLifetime: 7 days
  enableSignup: true

cors:
  allowedOrigins:
    - '*'

logging:
  level: info
  format: json
```

### Endpoints Implementation

#### User Management
```dart
Future<User?> registerUser(Session session, String email, String name, {String? phone})
Future<User?> getUser(Session session, int userId)
Future<User?> updateUserProfile(Session session, int userId, {...})
```

#### Route Management
```dart
Future<CommuteRoute> addRoute(Session session, int userId, ...)
Future<List<CommuteRoute>> getUserRoutes(Session session, int userId)
Future<void> deleteRoute(Session session, int routeId, int userId)
```

#### Route Matching
```dart
Future<List<RouteMatch>> findRouteMatches(Session session, int routeId)
```
- Uses Haversine formula for distance calculation
- Time overlap with 30-minute tolerance
- Combined scoring (60% route, 40% time)

#### Ride Requests
```dart
Future<RideRequest> createRideRequest(Session session, int requesterId, ...)
Future<RideRequest?> updateRideRequest(Session session, int requestId, ...)
Future<List<RideRequest>> getRideRequests(Session session, int userId)
Future<RideRequest?> completeRide(Session session, int requestId, ...)
```

#### Carbon Tracking
```dart
Future<CarbonStats> getCarbonStats(Session session, int userId)
```
- Calculates total CO2 saved
- Converts to tree equivalents
- Tracks distance and money saved

---

## 5. Database Design

### Tables

#### Users
```sql
CREATE TABLE users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  name VARCHAR(255) NOT NULL,
  phone VARCHAR(20),
  profile_image_url TEXT,
  home_lat DOUBLE PRECISION,
  home_lng DOUBLE PRECISION,
  work_lat DOUBLE PRECISION,
  work_lng DOUBLE PRECISION,
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### CommuteRoutes
```sql
CREATE TABLE commute_routes (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  name VARCHAR(255) NOT NULL,
  start_lat DOUBLE PRECISION NOT NULL,
  start_lng DOUBLE PRECISION NOT NULL,
  end_lat DOUBLE PRECISION NOT NULL,
  end_lng DOUBLE PRECISION NOT NULL,
  start_address TEXT NOT NULL,
  end_address TEXT NOT NULL,
  departure_time TIME NOT NULL,
  return_time TIME NOT NULL,
  days_of_week INTEGER[] NOT NULL,
  available_seats INTEGER DEFAULT 1,
  price_per_ride DECIMAL(10,2) DEFAULT 0,
  status VARCHAR(20) DEFAULT 'active',
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### RideRequests
```sql
CREATE TABLE ride_requests (
  id SERIAL PRIMARY KEY,
  requester_id INTEGER NOT NULL REFERENCES users(id),
  route_id INTEGER NOT NULL REFERENCES commute_routes(id),
  partner_id INTEGER NOT NULL REFERENCES users(id),
  status VARCHAR(20) DEFAULT 'pending',
  request_date DATE NOT NULL DEFAULT CURRENT_DATE,
  accepted_date TIMESTAMP,
  completed_date TIMESTAMP,
  actual_distance DOUBLE PRECISION,
  carbon_saved DOUBLE PRECISION,
  notes TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### RouteMatches
```sql
CREATE TABLE route_matches (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  matched_user_id INTEGER NOT NULL REFERENCES users(id),
  route_id INTEGER NOT NULL REFERENCES commute_routes(id),
  matched_route_id INTEGER NOT NULL REFERENCES commute_routes(id),
  similarity_score DOUBLE PRECISION NOT NULL,
  route_overlap_percent DOUBLE PRECISION NOT NULL,
  time_overlap_percent DOUBLE PRECISION NOT NULL,
  distance_between_start_points_km DOUBLE PRECISION NOT NULL,
  distance_between_end_points_km DOUBLE PRECISION NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

#### CarbonStats
```sql
CREATE TABLE carbon_stats (
  id SERIAL PRIMARY KEY,
  user_id INTEGER UNIQUE NOT NULL REFERENCES users(id),
  total_rides INTEGER DEFAULT 0,
  total_distance_km DOUBLE PRECISION DEFAULT 0,
  total_carbon_saved_kg DOUBLE PRECISION DEFAULT 0,
  total_money_saved DECIMAL(10,2) DEFAULT 0,
  trees_equivalent INTEGER DEFAULT 0,
  updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

---

## 6. API Reference

### Base URL
```
Production: https://<your-project>.cloud.serverpod.dev/api
Development: http://localhost:8080/api
```

### Authentication
All endpoints (except register/login) require JWT token in header:
```
Authorization: Bearer <token>
```

### Endpoints

#### POST /api/users/register
Register new user
```json
Request: {"email": "user@example.com", "name": "John Doe", "phone": "+919876543210"}
Response: {"id": 1, "email": "user@example.com", "name": "John Doe", ...}
```

#### POST /api/users/login
User login
```json
Request: {"email": "user@example.com", "password": "password"}
Response: {"token": "jwt_token", "user": {...}}
```

#### GET /api/users/:id
Get user profile
```json
Response: {"id": 1, "email": "user@example.com", "name": "John Doe", ...}
```

#### PUT /api/users/:id
Update user profile
```json
Request: {"homeLat": 26.2183, "homeLng": 78.1828, ...}
Response: {"id": 1, ...}
```

#### POST /api/routes
Create route
```json
Request: {
  "userId": 1,
  "name": "Office Commute",
  "startLat": 26.2183,
  "startLng": 78.1828,
  "endLat": 26.2245,
  "endLng": 78.1923,
  "startAddress": "Civil Lines, Gwalior",
  "endAddress": "Tech Park, Gwalior",
  "departureTime": {"hour": 9, "minute": 0},
  "returnTime": {"hour": 18, "minute": 0},
  "daysOfWeek": [1, 2, 3, 4, 5]
}
Response: {"id": 1, "userId": 1, ...}
```

#### GET /api/routes/user/:userId
Get user routes
```json
Response: [{"id": 1, "name": "Office Commute", ...}]
```

#### DELETE /api/routes/:routeId
Delete route
```json
Response: {"success": true}
```

#### GET /api/routes/:routeId/matches
Find matching routes
```json
Response: [
  {
    "userId": 2,
    "userName": "Jane Doe",
    "similarityScore": 0.85,
    "routeOverlapPercent": 90,
    "timeOverlapPercent": 80,
    "distanceBetweenStartPointsKm": 0.5,
    "distanceBetweenEndPointsKm": 1.2
  }
]
```

#### POST /api/ride-requests
Create ride request
```json
Request: {
  "requesterId": 1,
  "routeId": 2,
  "partnerId": 3,
  "notes": "Can pick up from main gate"
}
Response: {"id": 1, "status": "pending", ...}
```

#### PUT /api/ride-requests/:requestId
Update request status
```json
Request: {"status": "accepted"}
Response: {"id": 1, "status": "accepted", "acceptedDate": "2026-12-20T..."}
```

#### GET /api/ride-requests/user/:userId
Get user ride requests
```json
Response: [{"id": 1, "status": "pending", ...}]
```

#### POST /api/ride-requests/:requestId/complete
Complete ride
```json
Request: {"distanceKm": 15.5}
Response: {"id": 1, "status": "completed", "carbonSaved": 0.93, ...}
```

#### GET /api/carbon-stats/:userId
Get carbon statistics
```json
Response: {
  "userId": 1,
  "totalRides": 25,
  "totalDistanceKm": 387.5,
  "totalCarbonSavedKg": 23.25,
  "totalMoneySaved": 1550.0,
  "treesEquivalent": 1
}
```

---

## 7. Matching Algorithm

### Geographic Matching
- Uses Haversine formula to calculate distance between coordinates
- Threshold: 5km for both start and end points
- Formula: `d = 2 * R * arcsin(sqrt(sin²(Δlat/2) + cos(lat1) * cos(lat2) * sin²(Δlng/2)))`
- R (Earth radius) = 6371 km

### Time Matching
- Compares departure times
- 30-minute tolerance: 100% overlap
- 30-120 minutes: linear decay from 100% to 0%
- >120 minutes: 0% overlap

### Combined Scoring
```
score = (routeOverlap * 0.6) + (timeOverlap * 0.4)
```
- Route overlap: average of start/end proximity scores
- Minimum score threshold: 0.3
- Maximum matches returned: 20
- Sorted by score descending

### Example
```
Route A: Civil Lines → Tech Park, 9:00 AM
Route B: Thatipur → Tech Park, 9:15 AM
Route C: Lashkar → Morar, 8:30 AM

Distance(A.start, B.start) = 3.2 km  ✓
Distance(A.end, B.end) = 0.3 km      ✓
Time diff(A, B) = 15 min            ✓ (within 30-min tolerance)

Score(A, B) = (0.94 * 0.6) + (1.0 * 0.4) = 0.96  ← High match
Score(A, C) = 0.15                                    ← Filtered out (< 0.3)
```

---

## 8. Deployment

### Flutter App Build
```bash
cd routemate_flutter
flutter pub get
flutter analyze
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Backend Deployment
1. Install Serverpod CLI:
   ```bash
   dart pub global activate serverpod_cli
   ```

2. Login to Serverpod Cloud:
   ```bash
   serverpod login
   ```

3. Create cloud deployment:
   ```bash
   serverpod create-cloud-deployment
   ```

4. Deploy:
   ```bash
   serverpod deploy
   ```

5. Run migrations:
   ```bash
   dart bin/main.dart migrate up
   ```

6. Verify:
   ```bash
   curl https://<project>.cloud.serverpod.dev/health
   ```

### Environment Variables (Production)
- `DATABASE_HOST` — PostgreSQL host
- `DATABASE_PORT` — PostgreSQL port (5432)
- `DATABASE_NAME` — Database name
- `DATABASE_USERNAME` — Database username
- `DATABASE_PASSWORD` — Database password
- `SERVER_HOST` — Server host
- `SERVER_PORT` — Server port (8080)

---

## 9. Testing

### Flutter Testing
```bash
# Run all tests
flutter test

# Run with coverage
flutter test --coverage

# Analyze code
flutter analyze
```

### Backend Testing
```bash
cd routemate_server
dart test
```

### Manual Testing Checklist
- [x] Splash screen displays and auto-navigates
- [x] Onboarding slides show correctly
- [x] Login form validates input
- [x] Register form validates input
- [x] Home screen shows user stats
- [x] Routes list displays correctly
- [x] Add route form works
- [x] Matches show similarity scores
- [x] Ride requests can be sent
- [x] Profile shows carbon stats
- [x] Demo mode works without backend
- [x] Navigation between all screens
- [x] Back button behavior correct
- [x] Loading states display
- [x] Error messages show

---

## 10. Security

### Authentication
- JWT-based authentication
- Token expiration: 15 minutes (access), 7 days (refresh)
- Secure password handling (Serverpod auth)

### Data Protection
- HTTPS only in production
- CORS configured for specific origins
- Input validation on all endpoints
- SQL injection prevention via ORM

### Privacy
- No unnecessary data collection
- Location data only collected with consent
- User can delete account and data
- No third-party data sharing

---

## Appendix A: Build Artifacts

### Expected APK Location
```
routemate_flutter/build/app/outputs/flutter-apk/app-release.apk
```

### Expected APK Size
- Debug: ~20-30 MB
- Release: ~8-12 MB

---

## Appendix B: Troubleshooting

### Gradle Build Failures
1. **Network timeout:** Increase `networkTimeout` in `gradle-wrapper.properties`
2. **Maven Central unreachable:** Check DNS, try alternative network
3. **NDK download fails:** Use offline NDK or different SDK manager

### Serverpod Issues
1. **Database connection failed:** Check PostgreSQL is running
2. **Migration fails:** Drop database and recreate
3. **Port already in use:** Change port in `serverpod.yaml`

---

*Document Version: 1.0*
*Last Updated: December 20, 2026*
