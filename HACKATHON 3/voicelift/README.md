# VoiceLift - Accessibility OCR Mobile App

## Product Concept

VoiceLift is a mobile accessibility application that helps visually impaired users read printed text through their smartphone camera. It captures images of documents, signs, and notices, extracts text using on-device OCR (Google ML Kit), and reads the extracted text aloud using text-to-speech (TTS).

## Problem Solved

Visually impaired users face significant barriers when encountering printed information in daily life. Documents, signage, product labels, restaurant menus, and public notices are inaccessible without sighted assistance. VoiceLift removes this dependency by enabling instant, independent text recognition and audio output.

## Key Features

1. **Camera OCR Scanning** - Real-time camera capture with Google ML Kit text recognition
2. **Text-to-Speech** - Natural voice output with adjustable rate and pitch
3. **Multi-Language Support** - 6 languages (English, Hindi, Spanish, French, Arabic, Chinese)
4. **Scan History** - Persistent history of past scans with confidence indicators
5. **Accessibility-First UI** - High contrast, large text options, simple navigation
6. **Serverpod Backend** - Cloud-synced scan history via REST API

## Architecture

### Flutter Client
- Clean Architecture with BLoC pattern
- Camera integration via `camera` plugin
- OCR via `google_mlkit_text_recognition`
- TTS via `flutter_tts`
- State management via `flutter_bloc`
- Network via `http` client

### Serverpod Backend
- Protocol: `protocol.yaml`
- Endpoints: OCR processing, language list, history CRUD
- Database: PostgreSQL via Serverpod ORM
- Cloud deployment: Serverpod Cloud

## API Endpoints

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/api/scan/languages` | GET | Get supported languages |
| `/api/scan/process-image` | POST | Process image for OCR |
| `/api/history/list` | GET | Get scan history |
| `/api/history/save` | POST | Save scan result |
| `/api/history/delete` | POST | Delete scan |
| `/api/history/clear` | POST | Clear all history |

## Database Schema

Table: `scan_records`
- `id` (String, PK)
- `text` (Text)
- `language` (String)
- `confidence` (Double)
- `created_at` (DateTime)
- `user_id` (String, nullable)
- `image_path` (String, nullable)

## Testing

Tests included:
- `scan_bloc_test.dart` - BLoC state management tests
- `scan_datasource_test.dart` - API datasource unit tests with mock HTTP client

## Deployment

1. Deploy backend to Serverpod Cloud using `serverpod deploy`
2. Update `.env` with production Serverpod Cloud URL
3. Build Flutter APK: `flutter build apk --release`

## Known Limitations

- OCR runs on-device only (Google ML Kit); no cloud OCR fallback in this version
- Serverpod Cloud deployment requires valid credentials
- User authentication not implemented (anonymous usage)
- Limited offline capability (history stored locally)

## License

Built for Flutter Hackathon 3.0 by Gwalior Community.
