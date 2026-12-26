---
name: dishdecide-project
description: DishDecide hackathon project — photo-driven meal planner built with Flutter + Serverpod
metadata:
  type: project
---

# DishDecide — Project Plan

**What:** Photo-driven meal planner. Snap a photo of fridge/pantry ingredients → app analyzes colors → finds matching recipes ranked by ingredient match percentage.

**Why this idea:** Solves the universal "what's for dinner?" problem with a single photo. The photo-to-recipe pipeline via color analysis is distinctive, genuinely useful, and requires no external AI API — fully self-contained.

**Technology stack:**
- Flutter frontend (mobile)
- Serverpod backend (Dart)
- PostgreSQL database (via Serverpod)
- Serverpod Cloud deployment

**Workspace:** D:\LENOVO\DOWNLOAD\HACKATHON\HACKATHON 4

**File structure:**
- `dishdecide_client\` — Flutter app
- `dishdecide_server\` — Serverpod backend

**Key features:**
1. Camera/gallery photo capture for fridge/pantry scanning
2. Smart ingredient recognition (color-based heuristic analysis)
3. Recipe recommendation ranked by match percentage
4. Nutritional information per recipe
5. Grocery list generation
6. Weekly meal planner
7. Favorites and history

**Database tables:**
- `ingredients` — master ingredient list with color profile, category, nutrition
- `recipes` — recipe catalog with ingredients, nutrition, steps, difficulty
- `user_ingredients` — what each user has in stock (pantry)
- `user_recipes` — user favorites
- `meal_plans` — weekly meal planning
- `grocery_lists` — generated shopping lists

**APIs:**
- `analyzeImage` — accept image bytes, return detected ingredients
- `getRecipesByIngredients` — find recipes matching user's ingredients
- `addIngredientToPantry` / `removeIngredientFromPantry` / `getPantry`
- `addToFavorites` / `removeFromFavorites` / `getFavorites`
- `createMealPlan` / `getMealPlan`
- `generateGroceryList` — from meal plan
- `getRecipeDetail` — full recipe with nutrition
- `searchRecipes` — text search

**Submission:** December 20–26, 2026. Must deploy on Serverpod Cloud.
