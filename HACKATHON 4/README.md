# DishDecide

**Photo-driven meal planner. Snap a photo of your fridge, get instant recipe ideas.**

Built with Flutter frontend, Serverpod backend, PostgreSQL database.

## What It Does

1. **Snap or upload** a photo of your fridge/pantry
2. **AI-powered color analysis** detects what ingredients you have (no external API needed)
3. **Recipe matching** instantly shows which meals you can make, ranked by ingredient match
4. **Nutritional info** for every recipe
5. **Grocery lists** auto-generated from your meal plan
6. **Weekly meal planner** to plan ahead
7. **Favorites** to save recipes you love

## Technology Stack

| Layer | Technology |
|-------|-----------|
| Frontend | Flutter (mobile) |
| Backend | Serverpod (Dart) |
| Database | PostgreSQL |
| Deployment | Serverpod Cloud |

## Project Structure

```
dishdecide_client/          # Flutter mobile app
  lib/
    main.dart                # App entry point
    core/
      api/
        api_client.dart      # HTTP client
        dishdecide_service.dart  # Business logic
      models/
        models.dart          # Data models
    ui/
      themes/app_theme.dart  # Theme config
      screens/
        home_screen.dart
        camera_screen.dart
        pantry_screen.dart
        meal_plan_screen.dart
        search_screen.dart
        recipe_detail_screen.dart
        recipe_results_screen.dart

dishdecide_server/          # Serverpod backend
  bin/server.dart            # Server entry point
  lib/
    protocol.dart            # API data models
    src/
      database/
        database_connection.dart
      endpoints/
        dishdecide_endpoints.dart   # API handlers
        dishdecide_endpoints.g.dart # Generated code
```

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/dishdecide/analyzeImage` | POST | Analyze photo → detect ingredients |
| `/dishdecide/getRecipesByIngredients` | POST | Find recipes matching ingredients |
| `/dishdecide/addIngredientToPantry` | POST | Add ingredient to user stock |
| `/dishdecide/removeIngredientFromPantry` | POST | Remove ingredient |
| `/dishdecide/getPantry` | GET | List user ingredients |
| `/dishdecide/addToFavorites` | POST | Add recipe to favorites |
| `/dishdecide/removeFromFavorites` | POST | Remove from favorites |
| `/dishdecide/getFavorites` | GET | List favorites |
| `/dishdecide/saveMealPlan` | POST | Save meal plan entry |
| `/dishdecide/getMealPlan` | GET | Get weekly meal plan |
| `/dishdecide/generateGroceryList` | POST | Generate grocery list from meal plan |
| `/dishdecide/getRecipeDetail` | GET | Full recipe with nutrition |
| `/dishdecide/searchRecipes` | GET | Search recipes by text |

## Database Schema

- `ingredients` — 35 ingredients with color profiles, nutrition
- `recipes` — 18 recipes with ingredients, instructions, nutrition
- `user_ingredients` — user's pantry/stock
- `user_recipes` — user favorites
- `meal_plans` — weekly meal planning
- `grocery_lists` — generated shopping lists

## Setup

### Backend

```bash
cd dishdecide_server

# Install dependencies
dart pub get

# Set environment variables
export DB_HOST=localhost
export DB_PORT=5432
export DB_NAME=dishdecide
export DB_USER=postgres
export DB_PASSWORD=your_password

# Run server
dart run bin/server.dart
```

### Frontend

```bash
cd dishdecide_client

# Install dependencies
flutter pub get

# Update API_URL in lib/core/api/api_client.dart
# or pass via --dart-define=API_URL=http://your-server:8080

# Run app
flutter run
```

## Deployment

### Serverpod Cloud

1. Create a Serverpod Cloud project
2. Set database environment variables
3. Deploy:
   ```bash
   serverpod deploy
   ```

### Docker

```bash
cd dishdecide_server
docker build -t dishdecide-server .
docker run -p 8080:8080 \
  -e DB_HOST=your-db-host \
  -e DB_NAME=dishdecide \
  -e DB_USER=postgres \
  -e DB_PASSWORD=your_password \
  dishdecide-server
```

## Testing

```bash
# Backend tests
cd dishdecide_server
dart test

# Flutter tests
cd dishdecide_client
flutter test
```

## Hackathon

**Event:** Flutter Gwalior - Hackathon 4
**Dates:** December 20-26, 2026
**Prizes:** ₹50,000
**Requirements:** Flutter + Serverpod backend + Serverpod Cloud deployment

## Key Innovation

The photo-to-recipe pipeline uses **color-based heuristic analysis** of image bytes — no external AI API required. This makes the app fully self-contained and immediately deployable.
