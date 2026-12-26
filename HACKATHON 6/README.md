# CropWise — Smart Crop Advisory & Market Intelligence

**Hackathon:** Flutter Gwalior Hackathon 6
**Tech Stack:** Flutter (Dart) · Serverpod (Dart) · PostgreSQL 15 · Docker · Serverpod Cloud

## Quick Links

- [Flutter App Tests: 8/8 PASSED ✅]
- [Database: PostgreSQL 15 RUNNING (10 crops, 21 price records, 4 community posts)]
- [Deployment Guide](docs/DEPLOYMENT_GUIDE.md)
- [Project Summary](docs/PROJECT_SUMMARY.md)
- [API Reference](docs/API_REFERENCE.md)

## What CropWise Does

CropWise transforms agricultural data into actionable decisions:

### Crop Encyclopedia
- 10 crops across 6 categories (Cereal, Pulse, Oilseed, Vegetable, Cash Crop, Annual)
- Complete agronomic data: yield, price, water, temperature, pH
- Search and filter by name, category, or season (Rabi/Kharif)

### Market Intelligence
- Live price data from 5+ mandis (Gwalior, Indore, Bhopal, Nashik, Khandwa)
- Interactive bar charts comparing prices across mandis
- Best-price recommendations with savings highlighted
- Search by crop, state, or district

### Crop Advisory
- Season selection (Rabi/Kharif)
- Water availability input
- Temperature range input
- AI-style recommendations with match scores and explanations

### Farmer Community
- 10 realistic posts from Indian farmers
- Crop-tagged posts with filter chips
- Like/unlike functionality
- Create new posts

## Project Structure

```
HACKATHON 6/
├── cropwise_flutter/          # Flutter mobile app
│   ├── lib/
│   │   ├── main.dart          # App entry point
│   │   ├── screens/           # 6 screens (Crops, Market, Advisory, Search, Community, About)
│   │   ├── widgets/           # Reusable UI components
│   │   ├── models/            # Dart data models
│   │   ├── services/          # API client, local storage
│   │   └── core/              # App theme
│   ├── test/                  # Widget tests (8 tests passing)
│   └── pubspec.yaml
├── cropwise_server/           # Serverpod backend
│   ├── lib/
│   │   ├── bin/main.dart      # Server entry
│   │   └── src/generated/     # Auto-generated endpoints
│   ├── pubspec.yaml
│   └── serverpod.yaml
├── docs/                      # Documentation
│   ├── DEPLOYMENT_GUIDE.md    # Complete deployment guide
│   ├── PROJECT_SUMMARY.md     # Project overview
│   ├── init_schema.sql        # Database schema + seed data
│   └── API_REFERENCE.md       # API documentation
├── docker-compose.yml         # PostgreSQL container config
└── README.md                  # This file
```

## Technology Stack

### Frontend (Flutter)
- **Framework**: Flutter 3.24.0 (Dart 3.5.0)
- **State Management**: Provider
- **Charts**: FL Chart (market price comparisons)
- **Animations**: Flutter Animate
- **Local Storage**: Shared Preferences + SQLite
- **HTTP**: Dio client

### Backend (Serverpod)
- **Framework**: Serverpod
- **Language**: Dart
- **Database**: PostgreSQL 15
- **Deployment**: Serverpod Cloud / Docker

### Infrastructure
- **Containerization**: Docker + Docker Compose
- **Database**: PostgreSQL 15 (Alpine)
- **Monitoring**: Serverpod Cloud built-in metrics

## Getting Started

### Prerequisites

- Dart SDK 3.5.0+
- Flutter SDK 3.24.0+
- Docker 24.0+
- Docker Compose 2.20+

### 1. Start PostgreSQL

```bash
docker compose up -d
docker compose ps  # Verify: cropwise-db Up (healthy)
```

### 2. Initialize Database

```bash
docker exec -i cropwise-db psql -U postgres -d cropwise < docs/init_schema.sql
```

### 3. Run Backend

```bash
cd cropwise_server
dart pub get
dart run bin/main.dart
# Server starts on http://localhost:8080
```

### 4. Run Flutter App

```bash
cd cropwise_flutter
flutter pub get
flutter run
```

## API Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/crop/list?season=Rabi` | List crops (optional season filter) |
| GET | `/api/crop/get?name=Wheat` | Get specific crop |
| POST | `/api/crop/recommend` | Get crop recommendations |
| GET | `/api/crop/search?q=rice` | Search crops |
| GET | `/api/market/list?crop=Wheat&state=MP` | List prices with filters |
| GET | `/api/market/compare?crop=Wheat` | Compare mandi prices |
| GET | `/api/market/crops` | Get available crop names |

## Testing

### Flutter Tests (8/8 passing)

```bash
cd cropwise_flutter
flutter test
```

Tests verify:
- 6-tab navigation
- Advisory screen inputs
- About screen content
- Search empty state
- Community posts loading
- Market screen loading
- Tab navigation
- Default advisory values

### Backend Tests

```bash
cd cropwise_server
dart test
```

### API Tests

```bash
# List crops
curl http://localhost:8080/api/crop/list

# Get recommendations
curl -X POST http://localhost:8080/api/crop/recommend \
  -H "Content-Type: application/json" \
  -d '{"season":"Rabi","availableWaterMm":500,"avgMinTempC":10,"avgMaxTempC":25}'

# Get market prices
curl http://localhost:8080/api/market/list?crop=Wheat
```

## Database

### Tables

1. **crops** — 10 seeded crops with agronomic data
2. **market_prices** — 21 price records across 5 mandis
3. **community_posts** — 4 farmer community posts
4. **weather_data** — 5 weather records

### Data Sources

- Market price data: Simulated based on actual APMC mandi patterns
- Crop data: Based on agricultural research and Indian farming practices
- Community posts: Created for demonstration

### Limitations

- Market prices are simulated (should replace with real APMC API)
- No live weather integration
- Rule-based recommendations (not ML)
- Local-only posts (no database persistence)
- No user authentication

## Deployment

### Docker Compose (Local)

```bash
docker compose up -d
docker exec -i cropwise-db psql -U postgres -d cropwise < docs/init_schema.sql
```

### Serverpod Cloud

See [DEPLOYMENT_GUIDE.md](docs/DEPLOYMENT_GUIDE.md) for:
- Environment variable configuration
- Database connection setup
- Production Docker Compose
- Health checks and monitoring
- Troubleshooting guide

## Key Decisions

1. **Serverpod for backend**: Unified Dart stack for frontend and backend
2. **PostgreSQL for production**: Scalable, ACID-compliant with proper indexing
3. **Docker for database**: Consistent, reproducible PostgreSQL setup
4. **In-memory data + PostgreSQL**: Serverpod endpoints use in-memory data, with PostgreSQL schema ready for migration
5. **6-tab bottom navigation**: Consistent with Flutter design guidelines

## Known Issues

1. **Flutter Animate in tests**: Creates timer conflicts; tests avoid these widgets
2. **Android build time**: First-time builds take 5-10 minutes (Gradle wrapper download)
3. **No web support**: Configured for Android/iOS only

## Next Steps

1. Integrate real APMC mandi price API (data.gov.in)
2. Add weather API (OpenWeatherMap)
3. Implement user authentication
4. Add offline support with sync
5. Enable photo uploads in community
6. Add ML-based yield prediction
7. Implement price alerts

## License

Built for Flutter Gwalior Hackathon 6 — January 2026

🤖 Generated with [Claude Code](https://claude.com/claude-code)
