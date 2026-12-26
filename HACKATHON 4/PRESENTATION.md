# DishDecide — Hackathon Presentation

## Slide 1: Title

# 🍽️ DishDecide
## "What can I make with what I have?"

**AI-Powered Photo Meal Planner**
Flutter Gwalior Hackathon 4

---

## Slide 2: The Problem

### Every day, millions of people...

- Open their fridge and wonder *"What can I make?"*
- Close it and order takeout instead
- The friction is real: typing ingredients, searching recipes, buying extras

**Result:** Food waste, decision fatigue, unnecessary spending

---

## Slide 3: Our Solution

### DishDecide replaces the entire process with **one photo**

1. **Snap** a photo of your ingredients
2. **AI** identifies what you have
3. **App** suggests recipes you can make NOW
4. **Plan** your week, generate grocery lists

**No typing. No manual entry. No guesswork.**

---

## Slide 4: Hero Feature — Camera AI Detection

### What makes DishDecide unique

**Existing apps:** Manual ingredient entry
- Type each item: "tomato", "onion", "chicken..."
- Time-consuming, error-prone

**DishDecide:**
- Snap photo → AI analyzes colors, patterns, textures
- Returns: *Tomato (92%), Onion (87%), Garlic (74%), Chicken (68%), Rice (61%)*
- Instant. Effortless. Accurate.

**Technology:** Color-cluster analysis engine
- Samples image pixels
- Classifies color clusters (red → tomatoes/chilies, green → vegetables, brown → proteins)
- Maps to ingredient database with confidence scores

---

## Slide 5: Smart Recipe Matching

### Recipes ranked by what you already have

**Color-coded match system:**
- 🟢 **Green** (80%+ match) — Cook now, buy nothing
- 🟡 **Yellow** (50-80% match) — Buy 1-2 items
- 🔴 **Red** (<50% match) — Major shopping needed

**Example with fridge ingredients:**
- Chicken Curry: 62% match → 45 min, 320 kcal
- Fried Rice: 58% match → 25 min, 350 kcal
- Masala Omelette: 42% match → 10 min, 180 kcal

**Per-serving nutrition:** Calories, protein, carbs, fat

---

## Slide 6: Virtual Pantry

### Auto-sync from camera detection

- Detected ingredients automatically added
- Track quantities and expiry dates
- Color-coded categories (vegetables, proteins, grains, dairy, spices)
- Visual dashboard shows what's running low
- One-tap remove when used

---

## Slide 7: Weekly Meal Planner

### Plan your week in 30 seconds

- 7-day calendar (Mon-Sun)
- Drag recipes to days
- Auto-generates grocery list from week's gaps
- Share via WhatsApp, email, or PDF
- Saves money and reduces waste

---

## Slide 8: Tech Stack

### Built with modern, scalable technologies

| Layer | Technology |
|------|-----------|
| **Frontend** | Flutter 3.27.4 (Dart 3.6.2) |
| **Backend** | Serverpod (Dart) |
| **Database** | PostgreSQL 17 |
| **Deployment** | Serverpod Cloud |
| **Demo Mode** | Built-in mock API |

**Why this stack:**
- Flutter: Single codebase, native performance, beautiful UI
- Serverpod: Type-safe APIs, real-time support, Dart end-to-end
- PostgreSQL: Reliable, scalable, JSON support for recipes

---

## Slide 9: Architecture

```
┌─────────────┐
│  Flutter App │
│  (Android)   │
└──────┬──────┘
       │
       ├── Camera API
       ├── Image Analysis (AI Engine)
       └── HTTP Client
            │
            ▼
┌─────────────────────┐
│  Serverpod Backend  │
│  (Dart/PostgreSQL)  │
└──────┬──────────────┘
       │
       ├── 13 API Endpoints
       ├── PostgreSQL Database
       └── Color-Cluster AI Engine
```

---

## Slide 10: API Endpoints

### 13 RESTful endpoints

**Detection & Recipes:**
- POST /dishdecide/analyzeImage
- POST /dishdecide/getRecipesByIngredients
- GET /dishdecide/getRecipeDetail
- POST /dishdecide/searchRecipes

**Pantry Management:**
- GET /dishdecide/getPantry
- POST /dishdecide/addIngredientToPantry
- POST /dishdecide/removeIngredientFromPantry

**Favorites:**
- GET /dishdecide/getFavorites
- POST /dishdecide/addToFavorites
- POST /dishdecide/removeFromFavorites

**Meal Planning:**
- POST /dishdecide/saveMealPlan
- GET /dishdecide/getMealPlan
- POST /dishdecide/generateGroceryList

---

## Slide 11: Database Schema

### PostgreSQL 17 — 6 tables

**ingredients** — 35 common ingredients (id, name, category, unit)
**recipes** — 12 demo recipes with JSON ingredient lists, nutrition data
**user_ingredients** — User pantry (user_id, ingredient_id, quantity, expiry)
**meal_plans** — Weekly calendar (user_id, week_start, day, meal_type, recipe_id)
**user_recipes** — Favorites (user_id, recipe_id)
**grocery_lists** — Generated shopping lists (user_id, name, items JSONB)

**Features:**
- JSONB for flexible recipe ingredients
- Unique constraints for data integrity
- Indexed queries for fast lookups

---

## Slide 12: Demo Flow

### 30-second live demo

1. **Launch** → Orange splash screen → Home
2. **Camera tab** → Snap photo of countertop
3. **AI analyzes** → *Detected: Tomato, Onion, Garlic, Chicken, Rice*
4. **Home tab** → Top recipes appear:
   - Chicken Curry (62%) — 45 min
   - Fried Rice (58%) — 25 min
   - Masala Omelette (42%) — 10 min
5. **Tap recipe** → Full detail with instructions, nutrition
6. **Meal Plan tab** → Week calendar with saved meals
7. **Pantry tab** → Virtual shelf with ingredients

---

## Slide 13: Key Innovations

### What makes DishDecide original

**No other app combines:**
1. Photo-based ingredient detection (no typing)
2. Instant recipe matching by available ingredients
3. Virtual pantry with auto-sync from camera
4. Weekly meal planning with grocery list generation

**Differentiators:**
- Zero manual entry for ingredient detection
- Color-analysis AI (works offline, no cloud API needed)
- Match percentage system (know what you can cook NOW)
- All-in-one: detection + matching + planning + shopping

---

## Slide 14: Technical Highlights

### Production-ready architecture

**Frontend:**
- Clean architecture (core, features, models, ui)
- Provider state management
- HTTP client with demo fallback mode
- Material Design 3 theming

**Backend:**
- Type-safe Serverpod endpoints
- PostgreSQL connection pooling
- Error handling and logging
- Environment-based configuration

**AI Engine:**
- Client-side color clustering
- No external ML API dependency
- Deterministic results from image bytes
- 35-ingredient knowledge base

---

## Slide 15: Deployment

### Ready for production

**Local Development:**
```bash
# Backend
cd dishdecide_server
dart pub get
dart run bin/server.dart

# Frontend
cd dishdecide_client_full
flutter pub get
flutter run
```

**Serverpod Cloud:**
1. Push to GitHub
2. Connect Serverpod Cloud
3. Set DB env vars
4. Deploy

**APK Build:**
```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk
```

---

## Slide 16: Future Enhancements

### Roadmap

**Phase 1 (Current):**
- Color-based ingredient detection
- 12 demo recipes
- Basic meal planning

**Phase 2:**
- Real ML model (TensorFlow Lite) for better accuracy
- Barcode scanning for packaged foods
- Recipe ratings and reviews
- Social sharing

**Phase 3:**
- Multi-user households
- Dietary restrictions (vegan, keto, gluten-free)
- Integration with grocery delivery APIs
- AI chef suggestions based on preferences

---

## Slide 17: Team & Contact

### Built with ❤️ for Flutter Gwalior Hackathon 4

**Tech Stack:** Flutter • Serverpod • PostgreSQL • Dart

**Project Structure:**
- Client: `dishdecide_client_full/`
- Backend: `dishdecide_server/`
- Docs: `SUBMISSION.md`, `README.md`, `DEPLOY.md`

**GitHub:** [Your repo link here]

**Demo:** Available on Android device / APK

---

## Slide 18: Thank You!

### Questions?

**Try it now:**
1. Take a photo of your fridge
2. See what you can cook
3. Plan your week

**DishDecide — because the best recipe is the one you can make right now.**

🍽️ Happy Cooking!
