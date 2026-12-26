# VoiceLift — Product Documentation

## 1. Product Concept

**VoiceLift** is an accessibility mobile application that empowers visually impaired users to read printed text independently. By pointing their smartphone camera at any document, sign, or notice, users can instantly have text extracted and read aloud via on-device OCR + TTS.

**Problem:** Visually impaired individuals cannot independently read printed information — documents, menus, signage, product labels, public notices — without sighted assistance.

**Solution:** Real-time camera OCR with immediate text-to-speech output.

## 2. Architecture

```
voicelift/
├── client/                    # Flutter app
│   ├── lib/
│   │   ├── main.dart
│   │   ├── core/
│   │   │   ├── constants/     # AppConstants
│   │   │   ├── theme/         # AppTheme (light + dark)
│   │   │   └── utils/         # Entities (ScanResult, AppError)
│   │   ├── features/
│   │   │   ├── scan/          # OCR scan feature
│   │   │   │   ├── data/      # RemoteDataSource, RepositoryImpl
│   │   │   │   ├── domain/    # Repository interface, UseCases
│   │   │   │   └── presentation/  # BLoC, Pages, Widgets
│   │   │   └── home/          # Home/dashboard page
│   │   ├── history/           # Scan history page
│   │   └── settings/          # Settings page
│   ├── test/                  # Unit tests
│   └── pubspec.yaml
├── server/                    # Serverpod backend
│   ├── lib/
│   │   ├── main.dart
│   │   ├── src/
│   │   │   ├── protocol/      # Protocol definition
│   │   │   ├── generated/     # Endpoints, entities
│   │   │   └── endpoints/     # Business logic
│   ├── config/
│   │   └── server.yaml
│   ├── protocol.yaml
│   └── pubspec.yaml
└── docs/
    ├── PRODUCT.md
    ├── ARCHITECTURE.md
    ├── FEATURES.md
    ├── API.md
    ├── DATABASE.md
    ├── TESTS.md
    ├── DEPLOYMENT.md
    └── LIMITATIONS.md
```

## 3. Tech Stack

| Layer | Technology |
|-------|-----------|
| Mobile | Flutter 3.16+ |
| State Management | flutter_bloc 8.1 |
| OCR | google_mlkit_text_recognition |
| TTS | flutter_tts |
| Camera | camera plugin |
| Backend | Serverpod 1.1 |
| Database | PostgreSQL |
| Deployment | Serverpod Cloud |

## 4. Design Patterns

- **Clean Architecture** — separation of data/domain/presentation layers
- **BLoC Pattern** — unidirectional state flow
- **Repository Pattern** — abstraction over data sources
- **Use Case Pattern** — single-responsibility business logic
- **Dependency Injection** — constructor-based DI

## 5. Accessibility Features

- High contrast color scheme
- Large text toggle option
- Text-to-speech output
- Simple 4-tab navigation
- Screen reader compatible
- Portrait-only orientation
