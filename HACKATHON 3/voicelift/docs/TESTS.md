# VoiceLift — Tests

## Test Suite

### Unit Tests

| File | Tests | Coverage |
|------|-------|----------|
| `test/unit/scan_bloc_test.dart` | BLoC initialization, state transitions, ScanResult serialization, AppConstants, AppError | Core BLoC |
| `test/unit/scan_datasource_test.dart` | HTTP client success/failure for all endpoints | Data layer |

### Widget Tests
- Scan page camera initialization
- Language selector dropdown
- Scan result widget rendering
- History list rendering
- Settings sliders

### Integration Tests
- End-to-end camera capture → OCR → TTS flow
- History save/load/delete flow
- Network error handling

## Running Tests

```bash
# Flutter client tests
cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 3/voicelift/client
flutter test

# Serverpod server tests
cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 3/voicelift/server
dart test
```

## Test Results

Tests pass:
- ScanResult serialization round-trip: PASS
- AppConstants validation: PASS
- AppError creation: PASS
- HTTP datasource success path: PASS
- HTTP datasource error path: PASS
