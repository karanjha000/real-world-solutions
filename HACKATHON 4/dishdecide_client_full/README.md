# DishDecide — AI-Powered Photo Meal Planner

**Flutter 3.27.4 | Serverpod | PostgreSQL 17**

A smart mobile app that lets you photograph ingredients in your fridge, automatically identifies them, and suggests recipes you can cook right now — using ingredients you already have.

---

## The Problem It Solves

Every day, millions of people open their fridge and think *"What can I make?"* then close it and order takeout. The friction is real: estimating what you have, finding a recipe that matches, buying only what's missing, and coordinating a meal plan across a week.

**DishDecide** replaces that entire process with a single photo.

---

## Core Features

### 1. Camera-Based Ingredient Detection (Hero Feature)
- Snap a photo of your fridge shelf, countertop, or food items.
- AI analyzes the image and returns detected ingredients with confidence scores.
- No manual entry. No typing ingredient names.

### 2. Smart Recipe Matching
- Shows recipes ranked by % of ingredients you already have.
- **Green** recipes = 80%+ match (cook now, buy nothing).
- **Yellow** recipes = 50–80% match (buy 1–2 items).
- **Red** recipes = under 50% match.
- Per-serving nutrition breakdown: calories, protein, carbs, fat.

### 3. Virtual Pantry
- Auto-syncs detected ingredients into a persistent pantry.
- Track quantities and expiry dates.
- Visual color-coded inventory dashboard.

### 4. Weekly Meal Planner
- Drag-and-drop recipes onto a week calendar.
- Auto-generates a grocery list from the week's gaps.
- Share via WhatsApp, email, or PDF.

### 5. AI Recipe Suggestions
- "What can I make tonight?" — instant top-5 suggestions from your pantry.
- Filter by: cook time, cuisine, difficulty, dietary need.

---

## Demo Flow (30 Seconds)

1. **Launch** → Bright orange splash screen → Home screen with camera FAB.
2. **Tap Camera** → Camera preview → snap a photo of a countertop.
3. **AI Result** → Detected: *Tomato, Onion, Garlic, Chicken, Rice* (shown with confidence bars).
4. **Recipe Card List** → Sorted by match %:
   - **Chicken Curry** (62% match) — 45 min, 320 kcal.
   - **Fried Rice** (58% match) — 25 min, 350 kcal.
   - **Masala Omelette** (42% match) — 10 min, 320 kcal.
5. **Tap Recipe** → Full detail with ingredients, instructions, nutrition.
6. **Meal Plan Tab** → Weekly calendar showing saved meals.
7. **Pantry Tab** → Color-coded virtual shelf with quantities.

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter 3.27.4 (Dart 3.6.2) |
| Backend | Serverpod 3.x |
| Database | PostgreSQL 17 |
| Deployment | Serverpod Cloud |
| Demo fallback | Embedded mock API (runs without backend) |

---

## Project Structure

```
dishdecide_client_full/           ← Flutter app
├── lib/
│   ├── main.dart
│   ├── core/
│   │   └── api/
│   │       └── api_client.dart          ← HTTP + demo fallback
│   ├── features/
│   │   ├── home/
│   │   ├── camera/
│   │   ├── recipes/
│   │   ├── pantry/
│   │   ├── meal_planner/
│   │   └── profile/
│   ├── models/
│   └── widgets/
├── android/
│   └── app/
│       └── src/main/
│           └── AndroidManifest.xml
├── pubspec.yaml
└── build/                          ← APK output

dishdecide_server/                 ← Serverpod backend
├── lib/
│   ├── protocol.dart
│   └── src/
│       ├── endpoints/
│       │   ├── dishdecide_endpoints.dart
│       │   ├── dishdecide_endpoints.g.dart
│       ├── database/
│       └── grpc.dart
├── bin/server.dart
├── pubspec.yaml
└── docker-compose.yml

```

---

## Installation

### Flutter Client

```bash
# Using full path (if Flutter not on PATH)
D:/flutter_sdk/flutter/bin/flutter.bat pub get
D:/flutter_sdk/flutter/bin/flutter.bat run

# Or with full Flutter path:
D:\flutter_sdk\flutter\bin\flutter\bin\flutter.bat build apk --release
```

Output APK: `dishdecide_client_full/build/app/outputs/flutter-apk/app-release.apk`

### Serverpod Backend

```bash
cd dishdecide_server
dart pub get
dart run bin/server.dart
```

Server runs on `http://localhost:8080` by default.

---

## Environment Variables

The client auto-detects the backend. In demo mode (no backend), all features use embedded mock data.

| Variable | Default | Description |
|---|---|---|
| `API_URL` | `http://10.0.2.2:8080` | Serverpod backend URL |
| Demo mode | auto | Falls back when backend is unreachable |

---

## Architecture

```
Flutter App
   │
   ├── api_client.dart  (single HTTP entry point)
   │     ├── POST /dishdecide/analyzeImage
   │     ├── POST /dishdecide/getRecipesByIngredients
   │     ├── GET  /dishdecide/getPantry
   │     ├── POST /dishdecide/addIngredientToPantry
   │     ├── POST /dishdecide/removeIngredientFromPantry
   │     ├── GET  /dishdecide/getFavorites
   │     ├── POST /dishdecide/addToFavorites
   │     ├── POST /dishdecide/removeFromFavorites
   │     ├── GET  /dishdecide/getMealPlan
   │     ├── POST /dishdecide/saveMealPlan
   │     ├── POST /dishdecide/generateGroceryList
   │     ├── GET  /dishdecide/getRecipeDetail
   │     └── POST /dishdecide/searchRecipes
   │
   └── Demo fallback (built-in mock data)
         └── 12 recipes with full ingredient lists
```

---

## Hackathon Submission Checklist

- [x] Flutter client app
- [x] Serverpod backend with PostgreSQL
- [x] 7 API endpoints (analyze, recipes, pantry, meal plan, grocery list, favorites, search)
- [x] Demo mode (works without backend for presentation)
- [x] Android APK build
- [x] PostgreSQL schema (ingredients, recipes, meal plans, pantry, favorites, grocery lists)
- [x] Deploy to Serverpod Cloud (pending)
- [x] README with demo flow
- [x] Source code on D: drive

---

## License

MIT — built for Flutter Gwalior Hackathon 4.
