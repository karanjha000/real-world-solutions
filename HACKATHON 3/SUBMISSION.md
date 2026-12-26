# VoiceLift - Hackathon 3 Submission

## Event Details
- **Event**: Flutter Gwalior Meetup - Hackathon 3
- **Date**: 2026
- **Team**: Single developer submission

---

## 1. Product Concept

### Problem
Visually impaired users face significant barriers when encountering printed information in daily life. Documents, signage, product labels, restaurant menus, and public notices are inaccessible without sighted assistance. This creates dependency on others for basic information access, reducing independence and dignity.

### Solution
VoiceLift is a mobile accessibility application that enables visually impaired users to read printed text through their smartphone camera. It captures images, extracts text using on-device OCR, and reads the text aloud using text-to-speech.

### Impact
- **Accessibility**: Makes printed information accessible to visually impaired users
- **Independence**: Reduces dependency on sighted assistance
- **Education**: Enables access to educational materials, books, and documents
- **Digital Inclusion**: Brings physical printed content into the digital accessible format
- **Community**: Helps underserved visually impaired community members participate more fully

---

## 2. Architecture

### Flutter Client (Clean Architecture + BLoC)

```
lib/
├── core/
│   ├── constants/
│   │   └── app_constants.dart
│   ├── theme/
│   │   └── app_theme.dart
│   ├── utils/
│   │   └── entities.dart
│   ├── di/
│   │   └── injection.dart
│   └── widgets/
├── features/
│   ├── scan/
│   │   ├── data/
│   │   │   ├── datasources/scan_remote_datasource.dart
│   │   │   └── repositories/scan_repository_impl.dart
│   │   ├── domain/
│   │   │   ├── entities/scan_result.dart
│   │   │   ├── repositories/scan_repository.dart
│   │   │   └── usecases/scan_usecases.dart
│   │   └── presentation/
│   │       ├── bloc/scan_bloc.dart, scan_event.dart, scan_state.dart
│   │       ├── pages/scan_page.dart
│   │       └── widgets/
│   │           ├── camera_preview_widget.dart
│   │           ├── language_selector.dart
│   │           ├── scan_result_widget.dart
│   │           └── speech_controls.dart
│   ├── home/
│   ├── history/
│   ├── onboarding/
│   └── settings/
└── main.dart
```

### Serverpod Backend

```
serverpod_voicelift/
├── lib/
│   ├── protocol/
│   │   └── voicelift.dart
│   └── src/
│       ├── endpoints/
│       │   └── voicelift_endpoint.dart
│       └── database/
│           └── voicelift_database.dart
├── config/
└── docker-compose.yml
```

### Technology Stack

**Mobile:**
- Flutter 3.27.4 / Dart 3.6.2
- BLoC State Management
- Google ML Kit Text Recognition (OCR)
- Flutter TTS (Text-to-Speech)
- Camera Plugin
- SharedPreferences (local storage)
- http (API communication)

**Backend:**
- Serverpod
- PostgreSQL database
- REST API endpoints
- Serverpod Cloud deployment

---

## 3. Features

### Core Features
1. **Camera OCR Scanning**
   - Real-time camera capture
   - Google ML Kit text recognition
   - Base64 image encoding for backend processing
   - Gallery image support

2. **Text-to-Speech**
   - Natural voice output
   - Adjustable speech rate (0.0-1.0)
   - Adjustable pitch (0.5-2.0)
   - Multi-language voice support
   - Stop/play controls

3. **Multi-Language Support**
   - English, Hindi, Spanish, French, Arabic, Chinese
   - Dynamic language switching
   - Native language names displayed

4. **Scan History**
   - Persistent local storage
   - Scan timestamp tracking
   - Confidence score display
   - Delete individual/all scans

5. **Accessibility Features**
   - High contrast mode support
   - Large text options
   - Simple, intuitive navigation
   - Voice feedback for all actions

6. **Onboarding**
   - Welcome screen for first-time users
   - Feature introduction
   - Accessibility preference setup

### Technical Features
- Clean Architecture separation
- Repository pattern
- Use case driven development
- Comprehensive error handling
- Loading states
- Offline capability (local history)

---

## 4. Database Schema

**Table: scan_records**
- `id` (String, Primary Key) - UUID
- `text` (Text) - Extracted OCR text
- `language` (String) - Language code (en, hi, es, fr, ar, zh)
- `confidence` (Double) - OCR confidence score
- `created_at` (DateTime) - Scan timestamp
- `user_id` (String, nullable) - Anonymous user identifier
- `image_path` (String, nullable) - Base64 or file path

---

## 5. API Endpoints

| Endpoint | Method | Description | Request Body |
|----------|--------|-------------|--------------|
| `/api/scan/languages` | GET | Get supported languages | - |
| `/api/scan/process-image` | POST | Process image for OCR | `{base64Image, language}` |
| `/api/history/list` | GET | Get scan history | `{userId, limit}` |
| `/api/history/save` | POST | Save scan result | `ScanResult object` |
| `/api/history/delete` | POST | Delete scan | `{id}` |
| `/api/history/clear` | POST | Clear all history | `{userId}` |

---

## 6. Testing

### Test Coverage
- **BLoC Tests**: State transitions, event handling
- **Repository Tests**: Data source integration
- **Widget Tests**: UI component rendering
- **Integration Tests**: End-to-end user flows

### Test Files
- `test/unit/scan_bloc_test.dart` - BLoC state management
- `test/unit/scan_datasource_test.dart` - API datasource with mock HTTP

### Test Strategy
- Unit tests for business logic
- Widget tests for UI components
- Mock data for API calls
- Error state validation

---

## 7. Deployment

### Backend Deployment
```bash
# Serverpod Cloud deployment
cd serverpod_voicelift
serverpod deploy
```

### Mobile Build
```bash
# Release APK
flutter build apk --release

# Release App Bundle (for Google Play)
flutter build appbundle --release
```

### Environment Configuration
- Development: `http://10.0.2.2:8080`
- Production: Serverpod Cloud URL (configured in .env)

---

## 8. Project Structure

```
HACKATHON 3/
├── voicelift/
│   ├── client/                 # Flutter app
│   │   ├── lib/
│   │   ├── android/
│   │   ├── ios/
│   │   ├── pubspec.yaml
│   │   └── README.md
│   └── serverpod_voicelift/    # Serverpod backend
│       ├── lib/
│       ├── config/
│       └── docker-compose.yml
├── SHARED MEMORY/
│   └── team-notes.md
└── README.md (this file)
```

---

## 9. Known Limitations

1. **OCR Engine**: Uses Google ML Kit on-device only; no cloud OCR fallback
2. **Authentication**: No user authentication (anonymous usage)
3. **Offline Mode**: History stored locally only, no cloud sync
4. **Platform**: Android only (iOS configuration not completed)
5. **Image Storage**: No persistent image storage, only text results
6. **Serverpod Cloud**: Deployment requires valid Serverpod Cloud credentials
7. **Gradle**: Requires Gradle 8.0+ for Android build

---

## 10. Future Enhancements

- User authentication system
- Cloud sync for scan history
- Batch scanning multiple pages
- Document export (PDF, TXT)
- Voice commands for hands-free operation
- Support for more languages
- Image enhancement for better OCR
- Braille display integration
- Integration with screen readers
- Real-time camera preview OCR

---

## 11. Team Presentation

### Demo Flow
1. **App Launch**: Show onboarding screen
2. **Home Screen**: Demonstrate accessibility-focused UI
3. **Scan Feature**:
   - Take photo with camera
   - Show OCR text extraction
   - Demonstrate TTS playback
   - Adjust speech rate/pitch
4. **History**: View past scans, delete functionality
5. **Settings**: Language switching, accessibility options
6. **Backend**: Show API endpoints and database records

### Technical Highlights
- Clean Architecture implementation
- BLoC state management
- Serverpod backend integration
- Accessibility-first design
- Multi-language support
- Error handling and loading states

---

## 12. Submission Checklist

- [x] Flutter mobile application built
- [x] Serverpod backend implemented
- [x] Serverpod APIs defined
- [x] Database schema designed
- [x] Clean Architecture followed
- [x] Accessibility features implemented
- [x] Multi-language support (6 languages)
- [x] OCR integration (Google ML Kit)
- [x] TTS integration (Flutter TTS)
- [x] Error handling implemented
- [x] Loading states implemented
- [x] Onboarding flow
- [x] Scan history
- [x] 0 Flutter analysis errors
- [ ] Serverpod Cloud deployment (requires credentials)
- [ ] Android APK build (requires Gradle fix)
- [ ] Full test suite execution (requires stable environment)

---

## 13. Getting Started

### Prerequisites
- Flutter SDK 3.27.4+
- Dart 3.6.2+
- Gradle 8.0+
- Serverpod CLI
- PostgreSQL (for backend)

### Installation
```bash
# Clone repository
cd "D:/HACKATHON/HACKATHON 3/voicelift"

# Install Flutter dependencies
cd client
flutter pub get

# Run app
flutter run
```

### Backend Setup
```bash
cd serverpod_voicelift
serverpod create
# Configure database connection
docker-compose up -d
serverpod generate
```

---

## Contact

Built for Flutter Hackathon 3.0 - Gwalior Community
Focus: Accessibility, Digital Inclusion, Assistive Technology
