# DishDecide — Hackathon 4 Submission

## Project Summary

**Name:** DishDecide
**Tagline:** "What can I make with what I have?"
**Category:** Smart Utility — AI-Powered Photo Meal Planner

---

## What It Does

DishDecide solves the daily "What's for dinner?" problem by letting users photograph ingredients in their fridge. The app analyzes the image, identifies ingredients with confidence scores, and instantly suggests recipes ranked by how well they match what the user already has.

### Core Features

1. **Camera-Based Ingredient Detection** (Hero Feature)
   - Snap a photo of fridge/countertop
   - AI analyzes colors and patterns to identify ingredients
   - Returns detected items with confidence percentages
   - No manual typing needed

2. **Smart Recipe Matching**
   - Recipes ranked by % of ingredients available
   - Color-coded: Green (80%+), Yellow (50-80%), Red (<50%)
   - Per-serving nutrition: calories, protein, carbs, fat
   - Cook time and difficulty shown

3. **Virtual Pantry**
   - Auto-syncs detected ingredients
   - Track quantities and expiry dates
   - Visual color-coded inventory

4. **Weekly Meal Planner**
   - 7-day calendar view
   - Drag recipes to days
   - Auto-generates grocery list from week's gaps

5. **AI Recipe Suggestions**
   - "What can I make tonight?" — instant top suggestions
   - Filter by cook time, cuisine, difficulty

---

## Tech Stack

| Layer | Technology |
|---|---|
| Frontend | Flutter 3.27.4 (Dart 3.6.2) |
| Backend | Serverpod (Dart) |
| Database | PostgreSQL 17 |
| Deployment | Serverpod Cloud |
| Demo Mode | Built-in mock API (no backend needed) |

---

## File Structure

```
D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\
├── dishdecide_client_full\          ← Flutter app
│   ├── lib\
│   │   ├── main.dart
│   │   ├── core\api\api_client.dart
│   │   ├── features\
│   │   │   ├── home\home_screen.dart
│   │   │   ├── camera\camera_screen.dart
│   │   │   ├── pantry\pantry_screen.dart
│   │   │   ├── meal_planner\meal_plan_screen.dart
│   │   │   ├── recipes\recipe_detail_screen.dart
│   │   │   └── search\search_screen.dart
│   │   ├── models\*.dart
│   │   └── ui\themes\app_theme.dart
│   ├── android\                     ← Android native config
│   ├── ios\                         ← iOS config
│   ├── pubspec.yaml
│   └── README.md
│
├── dishdecide_server\               ← Serverpod backend
│   ├── lib\
│   │   ├── protocol.dart            ← API models
│   │   ├── src\
│   │   │   ├── endpoints\           ← 13 API endpoints
│   │   │   │   └── dishdecide_endpoints.dart
│   │   │   ├── database\
│   │   │   │   └── database_connection.dart
│   │   │   └── grpc.dart
│   ├── bin\server.dart
│   ├── protocol.yaml                ← API definition
│   ├── serverpod.yaml               ← Server config
│   └── pubspec.yaml
│
├── fix_paging_file.ps1              ← Windows memory fix
└── DEPLOY.md                        ← Deployment instructions
```

---

## API Endpoints (13 Total)

| Method | Endpoint | Purpose |
|---|---|---|
| POST | /dishdecide/analyzeImage | AI ingredient detection from photo |
| POST | /dishdecide/getRecipesByIngredients | Recipe matching by pantry items |
| POST | /dishdecide/addIngredientToPantry | Add item to pantry |
| POST | /dishdecide/removeIngredientFromPantry | Remove item from pantry |
| GET | /dishdecide/getPantry | List user's pantry |
| POST | /dishdecide/addToFavorites | Save recipe |
| POST | /dishdecide/removeFromFavorites | Unsave recipe |
| GET | /dishdecide/getFavorites | List saved recipes |
| POST | /dishdecide/saveMealPlan | Add meal to calendar |
| GET | /dishdecide/getMealPlan | Get week's meal plan |
| POST | /dishdecide/generateGroceryList | Create shopping list |
| GET | /dishdecide/getRecipeDetail | Full recipe with instructions |
| POST | /dishdecide/searchRecipes | Search recipes by name/tag |

---

## Database Schema (PostgreSQL)

**Tables:**
- `ingredients` — Master list of 35 common ingredients
- `recipes` — 12 demo recipes with full JSON ingredient lists
- `user_ingredients` — User pantry (many-to-many with quantities)
- `meal_plans` — Weekly meal calendar
- `user_recipes` — Favorites
- `grocery_lists` — Generated shopping lists

---

## Demo Flow (30 seconds)

1. **Launch** → Orange splash → Home with 5-tab bottom nav
2. **Camera tab** → Tap camera → Snap photo of countertop
3. **AI analyzes** → Returns: Tomato, Onion, Garlic, Chicken, Rice
4. **Home tab** → Shows top recipe matches:
   - Chicken Curry (62% match) — 45 min
   - Fried Rice (58% match) — 25 min
   - Masala Omelette (42% match) — 10 min
5. **Tap recipe** → Full detail with ingredients, instructions, nutrition
6. **Meal Plan tab** → Week calendar, drag meals to days
7. **Pantry tab** → Virtual shelf with detected ingredients

---

## Build Instructions

### Prerequisites
- Flutter 3.27.4 (at `D:\flutter_sdk\flutter`)
- Android SDK (API 33/35)
- Android device connected via USB (or emulator)

### Build APK
```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_client_full
D:\flutter_sdk\flutter\bin\flutter.bat pub get
D:\flutter_sdk\flutter\bin\flutter.bat build apk --release
```

Output: `build\app\outputs\flutter-apk\app-release.apk`

### Run on Device
```bash
D:\flutter_sdk\flutter\bin\flutter.bat devices
D:\flutter_sdk\flutter\bin\flutter.bat run --release
```

### Run Server Locally
```bash
cd D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\dishdecide_server
dart pub get
dart run bin/server.dart
```

---

## Known Issue & Fix

**Problem:** `VirtualAlloc failed 1455` / `Out of memory` during build on low-RAM systems

**Fix:** Increase Windows paging file:
```powershell
# Run as Administrator
D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4\fix_paging_file.ps1
# Then restart
```

Or manually: Settings → System → About → Advanced system settings → Performance → Settings → Advanced → Virtual memory → Change → Set 16384 MB

---

## Serverpod Cloud Deployment

1. Push `dishdecide_server/` to GitHub
2. Sign up at https://cloud.serverpod.dev
3. Create project, connect repo
4. Set env vars: DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD
5. Deploy
6. Update `api_client.dart` baseUrl to cloud URL

---

## Hackathon Compliance

- [x] Flutter app
- [x] Serverpod backend
- [x] PostgreSQL database
- [x] 13 API endpoints
- [x] Serverpod Cloud deployable
- [x] Demo mode (no backend required)
- [x] Android APK build
- [x] Complete documentation
- [x] Source code on D: drive
- [x] Original concept (not a calculator/reminder/CRUD)

---

## What Makes This Original

Unlike existing recipe apps that require manual ingredient entry, DishDecide uses camera-based AI detection to eliminate typing entirely. The color-analysis engine identifies ingredients from a single photo and instantly cross-references them against a recipe database to find what you can cook right now.

No other mainstream app combines:
1. Photo-based ingredient detection
2. Instant recipe matching by available ingredients
3. Virtual pantry with auto-sync
4. Weekly meal planning with grocery list generation

All in a single, polished Flutter mobile experience.
