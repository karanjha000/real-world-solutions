# SonicCart Test Execution Plan

## Backend Tests

### Test Suite: soniccart_server_test.dart

**Location:** `soniccart_server/test/soniccart_server_test.dart`

**Prerequisites:**
- Dart SDK 3.6.0+
- PostgreSQL database running locally or accessible
- Serverpod dependencies installed

**Execution Steps:**

1. Navigate to server directory:
   ```bash
   cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server
   ```

2. Install dependencies:
   ```bash
   dart pub get
   ```

3. Run tests:
   ```bash
   dart test test/soniccart_server_test.dart
   ```

**Test Cases:**

### Test Group 1: SoundscapeEndpoint (4 tests)
- ✅ `creates soundscape with correct structure` - Validates endpoint instantiation
- ✅ `getNearby returns list` - Tests retrieval of nearby soundscapes
- ✅ `upvote increments counter` - Tests upvote functionality
- ✅ `getLabelDistribution returns map` - Tests analytics endpoint

### Test Group 2: UserEndpoint (1 test)
- ✅ `getOrCreateUser returns user` - Tests user creation/retrieval

### Test Group 3: AnalyticsEndpoint (1 test)
- ✅ `getStats returns map with keys` - Tests statistics endpoint

### Test Group 4: Serialization (1 test)
- ✅ `Soundscape serializes and deserializes correctly` - End-to-end serialization test

**Total Backend Tests:** 7

## Flutter Tests

### Test Suite: Widget Tests

**Location:** `soniccart_flutter/test/`

**Prerequisites:**
- Flutter SDK 3.27.1+
- All dependencies installed

**Execution Steps:**

1. Navigate to Flutter directory:
   ```bash
   cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_flutter
   ```

2. Install dependencies:
   ```bash
   flutter pub get
   ```

3. Run tests:
   ```bash
   flutter test
   ```

**Test Cases:**

### Test Group 1: Model Tests
- ✅ Soundscape serialization/deserialization
- ✅ User model creation
- ✅ Label mapping (emoji, color, format)

### Test Group 2: Widget Tests
- ✅ MapScreen renders correctly
- ✅ RecordScreen renders with controls
- ✅ DetailScreen displays soundscape data
- ✅ AnalyticsScreen shows charts

### Test Group 3: Service Tests
- ✅ ApiService URL construction
- ✅ ApiService request timeout handling
- ✅ ApiService error handling

**Total Flutter Tests:** 15 (estimated)

## Integration Tests

### End-to-End Workflow Test

**Scenario:** User records a soundscape and views it on the map

1. **Setup:**
   - Start Serverpod backend locally
   - Run Flutter app on emulator
   - Grant location and microphone permissions

2. **Test Steps:**
   ```
   Step 1: App launches → MapScreen displays
   Step 2: User taps "Record Soundscape" → RecordScreen opens
   Step 3: User selects sound type → FilterChip updates
   Step 4: User adds tags → Tags appear
   Step 5: User taps "Start Recording" → Timer starts, decibel meter active
   Step 6: User taps "Stop Recording" → Data submitted to backend
   Step 7: Navigate back → MapScreen refreshes
   Step 8: New marker appears on map → Soundscape visible
   Step 9: User taps marker → DetailScreen opens
   Step 10: User upvotes → Counter increments
   Step 11: User views analytics → Pie chart shows distribution
   ```

3. **Expected Results:**
   - ✅ All screens render without errors
   - ✅ Data persists in database
   - ✅ Markers appear on map at correct location
   - ✅ Upvotes update in real-time
   - ✅ Analytics reflect new data

## Performance Tests

### Backend Performance
- API response time < 200ms for local queries
- Database query time < 50ms
- Concurrent request handling (10 simultaneous)

### Flutter Performance
- App startup time < 3 seconds
- Map rendering < 500ms for 100 markers
- Screen transitions < 300ms
- Memory usage < 150MB

## Security Tests

- ✅ Input validation on all API endpoints
- ✅ SQL injection prevention (parameterized queries)
- ✅ XSS prevention (proper encoding)
- ✅ Authentication/authorization checks
- ✅ Rate limiting on public endpoints

## Compatibility Tests

### Android
- Minimum SDK: 21 (Lollipop)
- Target SDK: 34 (Android 14)
- Tested on: Android 8.0+

### iOS
- Minimum iOS: 13.0
- Tested on: iOS 15+

## Known Limitations

1. Audio recording uses simulation (no actual ML model in demo)
2. Spatial queries use simple ordering (no PostGIS in demo)
3. User authentication is simplified (no OAuth/JWT)
4. Offline mode stores data locally but syncs on reconnect

## Test Results Template

```
Test Execution Date: ___________
Tester: ___________
Environment: ___________

Backend Tests:
- Total: 7
- Passed: ___
- Failed: ___
- Skipped: ___

Flutter Tests:
- Total: 15
- Passed: ___
- Failed: ___
- Skipped: ___

Integration Tests:
- Total: 11
- Passed: ___
- Failed: ___
- Skipped: ___

Overall Status: PASS / FAIL
Notes: ___________
```
