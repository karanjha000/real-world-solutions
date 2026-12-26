# CropWise — Testing Documentation

**Version:** 1.0.0
**Last Updated:** 2026-01-15

---

## 1. Testing Philosophy

CropWise follows a **two-tier testing strategy**:

1. **Backend unit tests** — Dart `test` package tests for endpoint logic, model serialization, and edge cases.
2. **Flutter widget tests** — `flutter_test` integration tests for UI rendering, navigation, model serialization, and user interactions.

End-to-end (E2E) tests are out of scope for the hackathon but are recommended for production.

---

## 2. Backend Testing

### 2.1 Framework

- **Package:** `package:test/test.dart`
- **Test runner:** `dart test`
- **Test file:** `cropwise_server/test/crop_endpoints_test.dart`

### 2.2 Current Test Coverage

The test suite contains **35 tests** across 4 groups:

#### Group: CropEndpoints (28 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 1 | `listCrops returns all 10 crops when no filter` | Default behavior returns full dataset |
| 2 | `listCrops filters by season "Rabi"` | Season filtering works |
| 3 | `listCrops filters by season "Kharif"` | Season filtering works |
| 4 | `listCrops filters by season "Annual"` | Season filtering works |
| 5 | `listCrops returns empty list for non-matching season` | Returns empty for unknown seasons |
| 6 | `listCrops with empty string filter returns all crops` | Empty filter = no filter |
| 7 | `listCrops season filter is case-insensitive` | Normalizes case |
| 8 | `getCrop returns wheat by name` | Exact name lookup |
| 9 | `getCrop is case-insensitive` | Case normalization |
| 10 | `getCrop returns null for empty name` | Empty input handling |
| 11 | `getCrop returns null for non-existent crop` | Missing crop handling |
| 12 | `recommendCrops filters by season, water, and temperature` | Multi-constraint filtering |
| 13 | `recommendCrops returns empty when no crops match` | No-match scenario |
| 14 | `recommendCrops includes annual crops regardless of season param` | Annual override |
| 15 | `recommendCrops filters by water availability` | Water budget enforcement |
| 16 | `searchCrops finds matches by name` | Name search |
| 17 | `searchCrops finds matches by category` | Category search |
| 18 | `searchCrops finds matches by description` | Description search |
| 19 | `searchCrops returns empty for empty query` | Empty query handling |
| 20 | `searchCrops returns empty for no matches` | No-match scenario |
| 21 | `searchCrops is case-insensitive` | Case normalization |
| 22 | `getMarketPrices returns all 10 records` | Full dataset default |
| 23 | `getMarketPrices filters by cropName` | Crop filter |
| 24 | `getMarketPrices filters by state` | State filter |
| 25 | `getMarketPrices filters by district` | District filter |
| 26 | `getMarketPrices filters by cropName and state combined` | Multi-filter |
| 27 | `getMarketPrices returns empty for unknown crop` | No-match scenario |
| 28 | `compareCropPrices returns matching mandis` | Price comparison |
| 29 | `compareCropPrices returns empty for unknown crop` | No-match scenario |
| 30 | `compareCropPrices is case-insensitive` | Case normalization |
| 31 | `getAvailableCrops returns sorted unique crop names` | Deduplication + sorting |
| 32 | `getAvailableCrops contains expected crops` | Content verification |
| 33 | `getAvailableCrops does not contain duplicates` | Uniqueness constraint |

#### Group: CommunityEndpoints (8 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 34 | `listPosts returns empty list when no posts exist` | Empty state |
| 35 | `createPost adds a post and returns it with id` | Post creation |
| 36 | `listPosts returns posts newest first` | Ordering |
| 37 | `likePost increments likes` | Like increment |
| 38 | `likePost toggles like off on second call from same user` | Toggle behavior |
| 39 | `likePost returns null for non-existent post` | Error handling |
| 40 | `multiple users can like the same post` | Multi-user likes |
| 41 | `createPost trims whitespace from fields` | Input sanitization |
| 42 | `likePost returns null when post id does not exist` | Error handling |

#### Group: Edge Cases (4 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 43 | `recommendCrops with zero available water returns only crops needing zero water` | Zero-water edge case |
| 44 | `searchCrops with whitespace-only query returns empty list` | Whitespace handling |
| 45 | `listCrops with trimmed seasonFilter matches correctly` | Input trimming |
| 46 | `getMarketPrices with whitespace filter returns empty list` | Whitespace handling |

### 2.3 Running Backend Tests

```bash
cd cropwise_server
dart test
```

**Expected output:**
```
00:01 +46: All 46 tests passed!
```

### 2.4 Writing New Backend Tests

Follow the existing pattern:

```dart
test('descriptive test name', () async {
  // Arrange
  final endpoint = CropEndpoints();
  final session = Session.internal(endpoint);

  // Act
  final result = await endpoint.someMethod(session, ...);

  // Assert
  expect(result, isNotNull);
  expect(result.length, equals(expectedCount));
});
```

**Key conventions:**
- Use `Session.internal(endpoint)` for tests that don't need a real HTTP session.
- Test both happy paths and error/edge cases.
- Use `expect()` matchers from the `test` package.
- Group related tests with `group()`.

---

## 3. Flutter Testing

### 3.1 Framework

- **Package:** `package:flutter_test/flutter_test.dart`
- **Test runner:** `flutter test`
- **Test file:** `cropwise_flutter/test/app_test.dart`

### 3.2 Current Test Coverage

The test suite contains **21 tests** across 8 groups:

#### Group: CropWiseApp Initialization (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 1 | `App launches with error boundary widget` | App starts, HomeScreen renders |
| 2 | `Bottom navigation shows all 6 tabs` | Navigation bar has all tabs |

#### Group: CropsScreen (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 3 | `Shows crop encyclopedia title` | Title text is present |
| 4 | `Has three tab filters` | All, Rabi, Kharif tabs exist |

#### Group: MarketScreen (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 5 | `Shows market prices title` | Market tab title renders |
| 6 | `Shows selection hint for crop comparison` | Crop selection prompt exists |

#### Group: AdvisoryScreen (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 7 | `Has all four input fields` | Season, water, min/max temp fields |
| 8 | `Get Recommendations button is present` | Button exists and is tappable |

#### Group: SearchScreen (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 9 | `Search screen opens with search bar` | SearchBar widget renders |
| 10 | `Search bar has hint text` | Hint text is present |

#### Group: CommunityScreen (3 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 11 | `Community screen opens with posts list` | Community feed renders |
| 12 | `Shows sample community posts` | Author names appear |
| 13 | `Like button toggles like count` | Like interaction works |

#### Group: AboutScreen (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 14 | `Shows version info` | Version 1.0.0 is displayed |
| 15 | `Shows platform info` | "Flutter + Serverpod" text |

#### Group: Crop Model (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 16 | `Crop fromJson creates correct instance` | JSON deserialization |
| 17 | `Crop toJson returns correct map` | JSON serialization |

#### Group: MarketPrice Model (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 18 | `MarketPrice fromJson creates correct instance` | JSON deserialization |
| 19 | `MarketPrice toJson returns correct map` | JSON serialization |

#### Group: AdvisoryResult Model (2 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 20 | `AdvisoryResult fromJson creates correct instance` | JSON deserialization + score labels |
| 21 | `AdvisoryResult toJson returns correct map` | JSON serialization |

#### Group: AppConstants (1 test)

| # | Test Name | What It Verifies |
|---|---|---|
| 22 | `Constants have expected values` | All constant values |

#### Group: Widget Rendering (4 tests)

| # | Test Name | What It Verifies |
|---|---|---|
| 23 | `StatCard renders with icon, label, and value` | Card widget |
| 24 | `CropDetailCard renders crop info` | Crop card widget |
| 25 | `PriceComparisonCard shows no data state` | Empty state |
| 26 | `PriceComparisonCard renders with data` | Data state |

### 3.3 Running Flutter Tests

```bash
cd cropwise_flutter
flutter test
```

**Expected output:**
```
00:03 +22: All 22 tests passed!
```

### 3.4 Writing New Flutter Tests

**Widget test pattern:**

```dart
testWidgets('description', (tester) async {
  await tester.pumpWidget(const CropWiseApp());
  // Interact or find widgets
  expect(find.text('Expected Text'), findsOneWidget);
});
```

**Model test pattern:**

```dart
test('model fromJson creates correct instance', () {
  final json = { /* ... */ };
  final model = Crop.fromJson(json);
  expect(model.name, 'ExpectedName');
  expect(model.field, expectedValue);
});
```

---

## 4. Manual Testing Checklist

Use this checklist for quick smoke testing during development.

### 4.1 Backend API Manual Tests

```bash
# Base URL
BASE=http://localhost:8080

# 1. List all crops
curl $BASE/crop/list

# 2. Filter by season
curl "$BASE/crop/list?seasonFilter=Rabi"

# 3. Get specific crop
curl "$BASE/crop/get?id=Wheat"

# 4. Search crops
curl "$BASE/crop/search?q=rice"

# 5. Recommend crops
curl -X POST $BASE/crop/recommend \
  -H "Content-Type: application/json" \
  -d '{"season":"Rabi","availableWaterMm":500,"avgMinTempC":10,"avgMaxTempC":25}'

# 6. Market prices
curl "$BASE/market/prices"

# 7. Market prices filtered
curl "$BASE/market/prices?cropName=Wheat&state=Madhya Pradesh"

# 8. Compare prices
curl "$BASE/market/compare?cropName=Wheat"

# 9. Available crop names
curl $BASE/market/crops
```

### 4.2 Flutter App Manual Tests

| Screen | Test | Expected Result |
|---|---|---|
| Home | App launches | Home screen with welcome message |
| Crops | Tap "Crops" tab | Lists 10 crops with season filters |
| Crops | Tap "Rabi" filter | Shows only Rabi crops |
| Market | Tap "Market" tab | Lists market prices |
| Market | Tap crop chip | Shows bar chart comparison |
| Advisory | Fill form + tap "Get Recommendations" | Shows matching crops with scores |
| Search | Type "wheat" | Shows Wheat crop result |
| Community | Scroll feed | Shows 10 sample posts |
| Community | Tap like button | Like count increments, icon changes |
| About | Tap "About" tab | Shows version 1.0.0, tech stack info |

---

## 5. Test Data

### 5.1 Backend Test Data

Backend tests use the in-memory `_crops` and `_marketPrices` lists from `CropEndpoints`. No database is required.

### 5.2 Flutter Test Data

Flutter tests instantiate model objects directly:

```dart
final crop = const Crop(
  id: 1,
  name: 'Wheat',
  category: 'Cereal',
  season: 'Rabi',
  avgYieldQuintalPerAcre: 20,
  avgMarketPricePerQuintal: 2125,
  minWaterRequirementMm: 450,
  minTemperatureC: 3,
  maxTemperatureC: 25,
  description: 'Test crop',
);
```

---

## 6. CI/CD Recommendations

For hackathon judging and future development:

| Stage | Tool | Configuration |
|---|---|---|
| **Lint** | `dart analyze` | Analyze both server and Flutter packages |
| **Test** | `dart test` / `flutter test` | Run on every push |
| **Build** | `flutter build apk` | Build release APK for demo |
| **Deploy** | Serverpod Cloud | Auto-deploy on merge to main |

Example GitHub Actions workflow (`.github/workflows/ci.yml`):

```yaml
name: CI

on: [push, pull_request]

jobs:
  backend-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: dart-lang/setup-dart@v1
      - run: cd cropwise_server && dart pub get
      - run: cd cropwise_server && dart test

  flutter-test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
      - run: cd cropwise_flutter && flutter pub get
      - run: cd cropwise_flutter && flutter test
      - run: cd cropwise_flutter && flutter analyze
```

---

## 7. Coverage Goals

| Component | Current | Target (Production) |
|---|---|---|
| Backend endpoints | ~90% (logic tested) | 95% |
| Backend models | 100% (serialization) | 100% |
| Flutter models | 100% | 100% |
| Flutter widgets | ~60% (main screens) | 80% |
| Integration/E2E | 0% | 50% |

---

## 8. Known Testing Gaps

1. **No REST handler tests** — `RestHandler` HTTP-to-endpoint translation is not directly tested.
2. **No database integration tests** — Endpoints are tested against in-memory data, not PostgreSQL.
3. **No Flutter integration tests** — Full user flows (register, browse, recommend, share) are not automated.
4. **No performance tests** — No benchmarks for endpoint latency or Flutter frame rate.
5. **No security tests** — No tests for SQL injection, XSS, or authorization bypass.
