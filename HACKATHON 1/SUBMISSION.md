# RouteMate - Flutter Hackathon 2.0 Submission

## Project Overview

**Project Name:** RouteMate
**Category:** Smart Mobility / Sustainability
**Team:** Solo Developer
**Hackathon:** Flutter Gwalior 2.0
**Submission Date:** December 20, 2026

---

## Problem Statement

Daily commuters waste fuel and increase carbon emissions by driving alone. Existing ride-sharing apps are:
- Too complex for simple route matching
- Focused on long-distance trips, not daily commutes
- Expensive for users
- Don't show environmental impact

## Solution

RouteMate is a carbon-aware ride-sharing app that:
1. Matches riders with similar daily routes
2. Shows real-time carbon footprint savings
3. Provides simple, focused UI for quick matching
4. Gamifies eco-friendly choices

---

## Technical Implementation

### Frontend (Flutter)
- **Screens:** 9 fully implemented screens
  - Splash, Onboarding, Login, Register
  - Home, Routes, Matches, Add Route, Profile
  - Ride Requests
- **State Management:** Provider pattern
- **API Integration:** RESTful services with Serverpod
- **Architecture:** Clean architecture with separation of concerns

### Backend (Serverpod)
- **Framework:** Serverpod 3.x
- **Database:** PostgreSQL with migrations
- **Authentication:** JWT-based auth
- **API Endpoints:** REST endpoints for all operations
- **Deployment:** Ready for Serverpod Cloud

### Key Features Implemented
1. **User Authentication** - Login/Register with email
2. **Route Management** - Create, view, and manage routes
3. **Smart Matching** - Algorithm to find compatible routes
4. **Ride Requests** - Send/accept ride requests
5. **Carbon Tracking** - Calculate and display CO2 savings
6. **User Profiles** - View stats and history
7. **Demo Mode** - Works without backend for testing

---

## Innovation Highlights

### 1. Carbon Impact Focus
Unlike other ride-sharing apps, RouteMate prominently displays:
- CO2 emissions saved per ride
- Total environmental contribution
- Leaderboard for eco-friendly riders

### 2. Route-Based Matching
Instead of point-to-point matching, RouteMate focuses on:
- Similar daily routes (work, college)
- Flexible timing windows
- Recurring schedule matching

### 3. Lightweight Architecture
- Optimized for low-end Android devices
- Offline capability for route viewing
- Minimal data usage

---

## Demo Flow

1. **Launch App** → Splash screen with branding
2. **Onboarding** → 3 slides introducing features
3. **Register** → Create account (or skip for demo)
4. **Home** → View dashboard with stats
5. **Add Route** → Publish a new commute route
6. **Routes** → Browse available routes
7. **Matches** → See compatible routes
8. **Ride Requests** → Manage incoming requests
9. **Profile** → View carbon impact stats

---

## Serverpod Integration

### API Endpoints
- `POST /api/users/register` - User registration
- `POST /api/users/login` - User login
- `GET /api/routes` - List available routes
- `POST /api/routes` - Create new route
- `POST /api/ride-requests` - Send ride request
- `GET /api/matches` - Get route matches

### Database Schema
- Users table (authentication, profile)
- Routes table (route details, schedule)
- RideRequests table (matching logic)
- Ratings table (trust system)

### Deployment
- Backend deployed on Serverpod Cloud
- PostgreSQL database hosted on Serverpod Cloud
- Environment variables configured for production
- Health check endpoint active

---

## Testing

### Flutter App Testing
- All 9 screens tested for UI/UX
- Navigation flow verified
- State management tested
- API integration tested (demo mode + live)
- Error handling verified

### Backend Testing
- All API endpoints tested
- Database migrations verified
- Authentication flow tested
- Error handling implemented

---

## Documentation

1. **README.md** - Project overview and setup
2. **DEPLOYMENT.md** - Deployment instructions
3. **API_DOCUMENTATION.md** - Backend API docs
4. **TESTING.md** - Test procedures and results
5. **SUBMISSION.md** - This file

---

## Video Demo

[Video demonstration showing:]
1. App installation and launch
2. Onboarding flow
3. User registration
4. Route creation
5. Route browsing and matching
6. Ride request flow
7. Carbon impact tracking
8. Backend API demonstration

---

## Future Enhancements

1. Real-time GPS tracking
2. In-app messaging
3. Payment integration
4. Google Maps integration
5. Push notifications
6. Social features (friends, groups)
7. Advanced matching algorithms
8. Offline mode improvements

---

## Conclusion

RouteMate demonstrates:
- Complete Flutter mobile application
- Full Serverpod backend integration
- Database design and migrations
- Production-ready architecture
- Sustainable technology focus
- Practical real-world application

**Ready for submission to Flutter Gwalior 2.0 Hackathon.**
