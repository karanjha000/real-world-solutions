# DishDecide — Final Project Summary

## Project: DishDecide
**Concept:** Photo-driven meal planner. Snap a photo of your fridge, get instant recipe ideas ranked by ingredient match.

**Location:** D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4

## Files Created: 30+

### Backend (Serverpod)
- [bin/server.dart](dishdecide_server/bin/server.dart) - Server entry with migrations + seed data
- [lib/protocol.dart](dishdecide_server/lib/protocol.dart) - All API data models
- [lib/src/database/database_connection.dart](dishdecide_server/lib/src/database/database_connection.dart) - PostgreSQL connection
- [lib/src/endpoints/dishdecide_endpoints.dart](dishdecide_server/lib/src/endpoints/dishdecide_endpoints.dart) - All 14 API endpoints + color analysis engine
- [lib/src/endpoints/dishdecide_endpoints.g.dart](dishdecide_server/lib/src/endpoints/dishdecide_endpoints.g.dart) - Generated endpoint class
- [pubspec.yaml](dishdecide_server/pubspec.yaml) - Server dependencies
- [serverpod.yaml](dishdecide_server/serverpod.yaml) - Serverpod config
- [Dockerfile](dishdecide_server/Dockerfile) - Container deployment

### Flutter Client
- [lib/main.dart](dishdecide_client/lib/main.dart) - App entry with bottom nav + routes
- [lib/core/api/api_client.dart](dishdecide_client/lib/core/api/api_client.dart) - HTTP client with DEMO MODE
- [lib/core/api/dishdecide_service.dart](dishdecide_client/lib/core/api/dishdecide_service.dart) - All API methods
- [lib/core/models/models.dart](dishdecide_client/lib/core/models/models.dart) - 9 data models
- [lib/ui/themes/app_theme.dart](dishdecide_client/lib/ui/themes/app_theme.dart) - Material3 theme
- [lib/ui/screens/home_screen.dart](dishdecide_client/lib/ui/screens/home_screen.dart) - Home with suggestions
- [lib/ui/screens/camera_screen.dart](dishdecide_client/lib/ui/screens/camera_screen.dart) - Photo capture + analysis
- [lib/ui/screens/recipe_results_screen.dart](dishdecide_client/lib/ui/screens/recipe_results_screen.dart) - Ranked recipe results
- [lib/ui/screens/recipe_detail_screen.dart](dishdecide_client/lib/ui/screens/recipe_detail_screen.dart) - Full recipe + nutrition
- [lib/ui/screens/pantry_screen.dart](dishdecide_client/lib/ui/screens/pantry_screen.dart) - User's ingredients
- [lib/ui/screens/meal_plan_screen.dart](dishdecide_client/lib/ui/screens/meal_plan_screen.dart) - Weekly meal planning
- [lib/ui/screens/search_screen.dart](dishdecide_client/lib/ui/screens/search_screen.dart) - Recipe search
- [pubspec.yaml](dishdecide_client/pubspec.yaml) - Flutter dependencies

### Tests
- [test_color_analysis.dart](test_color_analysis.dart) - Standalone color analysis tests
- [dishdecide_client/test/models_test.dart](dishdecide_client/test/models_test.dart) - Client model tests
- [dishdecide_server/test/server_test.dart](dishdecide_server/test/server_test.dart) - Server tests

### Documentation
- [README.md](README.md) - Full project documentation
- [SETUP.md](SETUP.md) - Setup + deployment guide
- [PROJECT.md](PROJECT.md) - Project plan
- [deploy.bat](deploy.bat) - Serverpod Cloud deployment script

## API Endpoints (14 total)

| Endpoint | Description |
|----------|-------------|
| POST /analyzeImage | Photo → detect ingredients via color analysis |
| POST /getRecipesByIngredients | Find recipes ranked by match % |
| POST /addIngredientToPantry | Add to user's stock |
| POST /removeIngredientFromPantry | Remove from stock |
| GET /getPantry | List user ingredients |
| POST /addToFavorites | Save recipe |
| POST /removeFromFavorites | Unsave recipe |
| GET /getFavorites | List saved recipes |
| POST /saveMealPlan | Save weekly meal |
| GET /getMealPlan | Get weekly plan |
| POST /generateGroceryList | Auto-generate shopping list |
| GET /getRecipeDetail | Full recipe + nutrition |
| GET /searchRecipes | Text search |

## Database (6 tables)
- ingredients (35 seeded items with color profiles + nutrition)
- recipes (18 seeded recipes with full instructions)
- user_ingredients (pantry)
- user_recipes (favorites)
- meal_plans (weekly planning)
- grocery_lists (shopping lists)

## Demo Mode
Run without backend: `flutter run --dart-define=USE_DEMO_MODE=true`
- 4 photo analysis scenarios (rich pantry, breakfast, vegetarian, seafood)
- 12 mock recipes with correct ingredient IDs
- Full pantry, meal plan, grocery list, search, and favorites

## Deployment
1. Install PostgreSQL, create `dishdecide` database
2. `cd dishdecide_server && dart pub get`
3. Set env vars: DB_HOST, DB_PORT, DB_NAME, DB_USER, DB_PASSWORD
4. `dart run bin/server.dart` (auto-creates tables + seeds data)
5. Deploy to Serverpod Cloud: `serverpod deploy`
6. Update API_URL in Flutter client

## Key Innovation
Color-based heuristic image analysis detects ingredients from photo bytes without any external AI API. Makes the app fully self-contained and immediately deployable.
