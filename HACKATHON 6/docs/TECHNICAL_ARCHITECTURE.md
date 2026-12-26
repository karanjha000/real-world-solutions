# CropWise — Technical Architecture Document

**Project:** CropWise — Smart Crop Advisory & Market Intelligence
**Hackathon:** Flutter Gwalior Hackathon 6
**Tech Stack:** Flutter (Dart) · Serverpod (Dart) · PostgreSQL 15
**Version:** 1.0.0

---

## 1. System Overview

CropWise is a mobile-first agricultural intelligence platform designed to reduce information asymmetry for small and marginal farmers. The system delivers three core capabilities through a unified interface:

1. **Crop Encyclopedia** — Reference data for 10 major Indian crops covering yield, market price, water requirement, and temperature range.
2. **Market Intelligence** — Mandi-level price comparison across states and districts, rendered as interactive bar charts.
3. **Crop Advisory** — Rule-based recommendation engine that filters crops by season, water availability, and temperature constraints.

### 1.1 High-Level Architecture

```
┌──────────────────────────────────────────────────────┐
│                   Flutter Mobile App                   │
│              (cropwise_flutter)                        │
│  ┌────────┬──────────┬──────────┬──────────┬────────┐│
│  │ Home   │ Crops    │ Market   │ Advisory │ Search ││
│  │ Screen │ Screen   │ Screen   │ Screen   │ Screen ││
│  └────┬───┴────┬─────┴────┬─────┴────┬─────┴───┬───┘│
│       │        │          │          │          │     │
│       └────────┴──────────┴──────────┴──────────┘     │
│                    ApiClient (HTTP)                    │
└───────────────────────┬──────────────────────────────┘
                        │ HTTP / JSON (REST)
                        ▼
┌──────────────────────────────────────────────────────┐
│              Serverpod Backend Server                  │
│              (cropwise_server)                         │
│                                                       │
│  ┌─────────────────────────────────────────────────┐  │
│  │  RestHandler                                    │  │
│  │  /crop/list  /crop/get  /crop/recommend         │  │
│  │  /crop/search /market/prices /market/compare    │  │
│  │  /market/crops                                  │  │
│  └───────────────────────┬─────────────────────────┘  │
│                          │                            │
│  ┌───────────────────────▼─────────────────────────┐  │
│  │  CropEndpoints                                  │  │
│  │  - In-memory reference data (dev)               │  │
│  │  - PostgreSQL queries (production)              │  │
│  └───────────────────────┬─────────────────────────┘  │
│                          │                            │
│  ┌───────────────────────▼─────────────────────────┐  │
│  │  DatabasePoolManager (Serverpod ORM)             │  │
│  └───────────────────────┬─────────────────────────┘  │
└─────────────────────────┼────────────────────────────┘
                          │
                          ▼
┌──────────────────────────────────────────────────────┐
│                PostgreSQL 15 Database                  │
│                   (cropwise)                           │
│  crops | market_prices | farmers                      │
│  advisory_requests | community_posts | post_likes     │
└──────────────────────────────────────────────────────┘
```

### 1.2 Design Principles

- **Mobile-first:** All UI screens are designed for 5-inch+ Android screens with Material 3.
- **Offline-capable:** Reference crop data is bundled in-memory; the server degrades gracefully without a database connection.
- **REST-first:** Public API is HTTP/JSON for maximum client compatibility; Serverpod binary protocol is available for future native clients.
- **Separation of concerns:** Endpoint logic is independent of transport; the `RestHandler` translates HTTP requests to endpoint method calls.

---

## 2. Backend Architecture

### 2.1 Serverpod Framework

The backend is built on **Serverpod 3.5+**, a Dart server framework that provides:

- **Endpoint system:** Typed, async method endpoints with `Session` parameter for per-request context.
- **Database ORM:** `DatabasePoolManager` and `DatabaseConnection` for parameterized SQL.
- **Migration runner:** Versioned migration files in `lib/src/generated/migrations/`.
- **REST bridge:** Custom `RestHandler` translates HTTP requests to Serverpod endpoint invocations.

### 2.2 Endpoints

| Endpoint Class | Registered Names | Purpose |
|---|---|---|
| `CropEndpoints` | cropEndpoint, marketEndpoint | Crop encyclopedia, market prices, advisory recommendations |
| `CommunityEndpoints` | communityEndpoint | Community posts, likes, stats |

### 2.3 Data Access Strategy

The backend uses a **dual-mode** data access pattern:

- **Development mode:** In-memory `List<Crop>` and `List<MarketPrice>` hardcoded in `CropEndpoints`. No database required.
- **Production mode:** PostgreSQL-backed queries via `DatabasePoolManager`. The `DatabaseHelper` class manages migration execution and initial data seeding.

### 2.4 Server Configuration

```yaml
# serverpod.yaml
server:
  port: 8080
  host: any

database:
  host: localhost
  port: 5432
  name: cropwise
  user: postgres
  password: ${DATABASE_PASSWORD}

endpoints:
  - name: cropEndpoint
    method: post
    library: cropwise_endpoints
  - name: marketEndpoint
    method: post
    library: cropwise_endpoints
  - name: communityEndpoint
    method: post
    library: cropwise_endpoints
  - name: advisoryEndpoint
    method: post
    library: cropwise_endpoints
```

The database password is injected via the `DATABASE_PASSWORD` environment variable and is never committed to version control.

---

## 3. Frontend Architecture

### 3.1 Flutter App Structure

```
cropwise_flutter/
├── lib/
│   ├── main.dart                    # App entry, Material 3 theme
│   ├── models/
│   │   ├── crop.dart                # Crop data class (JSON serialization)
│   │   ├── market_price.dart        # MarketPrice data class
│   │   └── advisory_result.dart     # AdvisoryResult with suitability scoring
│   ├── services/
│   │   └── api_client.dart          # HTTP client, base URL configurable
│   ├── screens/
│   │   ├── home_screen.dart         # Bottom nav shell (6 tabs)
│   │   ├── crops_screen.dart        # Crop encyclopedia with season filter
│   │   ├── market_screen.dart       # Price listing + comparison charts
│   │   ├── advisory_screen.dart     # Recommendation form + results
│   │   ├── search_screen.dart       # Full-text search across crops/market
│   │   ├── community_screen.dart    # Farmer community feed + likes
│   │   └── about_screen.dart        # Version, credits, data sources
│   └── widgets/
│       ├── crop_detail_card.dart    # Reusable crop info card
│       ├── price_comparison_card.dart # Bar chart via fl_chart
│       └── stat_card.dart           # Icon + label + value + trend widget
├── pubspec.yaml
└── test/
    └── app_test.dart                # Widget + model tests
```

### 3.2 Navigation

The app uses a **fixed bottom navigation bar** with 6 destinations:

| Tab | Screen | Icon |
|---|---|---|
| Home | `home_screen.dart` | Home |
| Crops | `crops_screen.dart` | Grain / Agriculture |
| Market | `market_screen.dart` | Trending Up |
| Advisory | `advisory_screen.dart` | Tips and Updates |
| Search | `search_screen.dart` | Search |
| Community | `community_screen.dart` | People |
| About | `about_screen.dart` | Info |

### 3.3 API Client

The `ApiClient` is a singleton HTTP wrapper that:
- Reads `API_BASE_URL` from `AppConstants` (configurable at build time).
- Deserializes JSON responses into typed Dart models (`Crop`, `MarketPrice`, `AdvisoryResult`).
- Handles HTTP errors with try/catch and surfaces messages to the UI.

### 3.4 Key Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter` | >= 3.24.0 | UI framework |
| `http` | ^1.2.0 | HTTP client |
| `fl_chart` | ^0.68.0 | Interactive bar charts for price comparison |
| `intl` | ^0.19.0 | Number/date formatting |
| `shared_preferences` | ^2.2.0 | Local persistence (settings, favorites) |
| `flutter_markdown_webview` | ^0.6.0 | Advisory result rendering |

---

## 4. Database Schema Overview

The PostgreSQL database (`cropwise`) contains 6 tables. The full schema is in `DATABASE_SCHEMA.sql`.

### 4.1 Entity Relationship Summary

```
farmers (1) ──┬── (N) advisory_requests
              │
              └── (N) community_posts (via author logic)

community_posts (1) ── (N) post_likes
```

```
crops (1) ── (N) market_prices  (logical join via crop_name)
```

### 4.2 Table Summary

| Table | Rows (seed) | Purpose |
|---|---|---|
| `crops` | 10 | Crop encyclopedia with yield, price, water, temperature |
| `market_prices` | 10 | Mandi-level daily price records |
| `farmers` | 0 (optional) | Farmer profiles for advisory personalization |
| `advisory_requests` | 0 (optional) | Farmer-submitted crop questions with expert responses |
| `community_posts` | 10 (seed) | Community forum posts with likes and pins |
| `post_likes` | 0 | Many-to-many likes tracking |

---

## 5. API Contract

All endpoints are exposed as REST routes under `http://<host>:8080`.

### 5.1 Crop Endpoints

#### `GET /crop/list`

List all crops, optionally filtered by season.

**Query Parameters:**
| Parameter | Type | Required | Description |
|---|---|---|---|
| `seasonFilter` | string | No | Season name (e.g. "Rabi", "Kharif", "Annual") |

**Response:** `200 OK` with JSON array of `Crop` objects.

**Example:**
```
GET /crop/list?seasonFilter=Rabi
```

#### `GET /crop/get`

Retrieve a single crop by name.

**Query Parameters:**
| Parameter | Type | Required | Description |
|---|---|---|---|
| `id` | string | Yes | Crop name (case-insensitive) |

**Response:** `200 OK` with `Crop` JSON, or `404 Not Found`.

**Example:**
```
GET /crop/get?id=Wheat
```

#### `POST /crop/recommend`

Get crop recommendations matching environmental constraints.

**Request Body (JSON):**
```json
{
  "season": "Rabi",
  "availableWaterMm": 500,
  "avgMinTempC": 10,
  "avgMaxTempC": 25
}
```

**Response:** `200 OK` with JSON array of matching `Crop` objects.

**Algorithm:**
A crop matches when ALL conditions hold:
- Season matches requested season, OR crop season is "Annual".
- `minWaterRequirementMm <= availableWaterMm`
- `avgMinTempC >= minTemperatureC`
- `avgMaxTempC <= maxTemperatureC`

#### `GET /crop/search`

Full-text search across crop names, categories, and descriptions.

**Query Parameters:**
| Parameter | Type | Required | Description |
|---|---|---|---|
| `q` | string | Yes | Search term (case-insensitive) |

**Response:** `200 OK` with JSON array of matching `Crop` objects.

### 5.2 Market Endpoints

#### `GET /market/prices`

List market prices with optional filters.

**Query Parameters:**
| Parameter | Type | Required | Description |
|---|---|---|---|
| `cropName` | string | No | Filter by crop name (case-insensitive) |
| `state` | string | No | Filter by state name (case-insensitive) |
| `district` | string | No | Filter by district name (case-insensitive) |

**Response:** `200 OK` with JSON array of `MarketPrice` objects.

#### `GET /market/compare`

Compare prices for a specific crop across all mandis.

**Query Parameters:**
| Parameter | Type | Required | Description |
|---|---|---|---|
| `cropName` | string | Yes | Crop to compare (case-insensitive) |

**Response:** `200 OK` with JSON array of `MarketPrice` objects for the crop.

#### `GET /market/crops`

List all unique crop names available in market data.

**Response:** `200 OK` with JSON array of strings (sorted alphabetically).

### 5.3 Crop JSON Object

```json
{
  "id": 1,
  "name": "Wheat",
  "category": "Cereal",
  "season": "Rabi",
  "avgYieldQuintalPerAcre": 20,
  "avgMarketPricePerQuintal": 2125,
  "minWaterRequirementMm": 450,
  "minTemperatureC": 3,
  "maxTemperatureC": 25,
  "description": "Staple cereal for cool dry climates."
}
```

### 5.4 MarketPrice JSON Object

```json
{
  "id": 1,
  "cropName": "Wheat",
  "mandiName": "Gwalior Mandi",
  "state": "Madhya Pradesh",
  "district": "Gwalior",
  "minPricePerQuintal": 2025,
  "modalPricePerQuintal": 2125,
  "maxPricePerQuintal": 2250,
  "priceUnit": "Rs/quintal",
  "arrivalDate": "2026-01-15",
  "commodityGrade": "FAQ"
}
```

### 5.5 Error Responses

All endpoints return errors in a consistent format:

```json
{
  "error": "Error description",
  "path": "/crop/get"
}
```

| Status | Meaning |
|---|---|
| 200 | Success |
| 404 | Resource not found |
| 500 | Internal server error |

---

## 6. Data Flow

### 6.1 Crop Recommendation Flow

```
User Input (Advisory Screen)
  │ season, water, minTemp, maxTemp
  ▼
ApiClient.recommendCrops(body)
  │ POST /crop/recommend
  ▼
RestHandler.handle()
  │ Parses JSON body
  ▼
CropEndpoints.recommendCrops(session, ...)
  │ Filters in-memory list OR PostgreSQL query
  ▼
Response: List<Crop> (matching constraints)
  ▼
UI: Renders recommendations with suitability labels
```

### 6.2 Market Price Comparison Flow

```
User selects crop (Market Screen)
  │ cropName = "Wheat"
  ▼
ApiClient.compareCropPrices("Wheat")
  │ GET /market/compare?cropName=Wheat
  ▼
RestHandler.handle()
  ▼
CropEndpoints.compareCropPrices(session, cropName)
  ▼
Response: List<MarketPrice> for Wheat across mandis
  ▼
UI: PriceComparisonCard renders bar chart via fl_chart
```

### 6.3 Community Post Flow

```
User creates post (Community Screen)
  │ authorName, title, content, cropTag
  ▼
ApiClient.createPost(body)
  ▼
CommunityEndpoints.createPost(session, ...)
  │ Inserts into _posts list or DB
  ▼
Response: CommunityPost with new ID
  ▼
UI: Appends to feed list, shows like button

User likes post
  │ postId, userId
  ▼
ApiClient.likePost(postId, userId)
  ▼
CommunityEndpoints.likePost(session, postId, userId)
  │ Toggles like, updates count
  ▼
Response: Updated CommunityPost
  ▼
UI: Refreshes like count and icon
```

---

## 7. Security

### 7.1 Current Measures (Hackathon Scope)

- **Database credentials** are injected via environment variables (`DATABASE_PASSWORD`) and are never committed to source control.
- **Input sanitization:** All endpoint parameters are trimmed and normalized; SQL queries use named parameters to prevent injection.
- **No authentication:** The current API is open (no JWT, no OAuth). This is acceptable for a hackathon prototype.

### 7.2 Production Hardening Recommendations

| Area | Recommendation |
|---|---|
| Authentication | Add JWT-based auth; farmer profiles linked to phone number OTP. |
| Authorization | Role-based access: farmers read/write own advisory requests, admins moderate posts. |
| Input validation | Server-side schema validation using JSON Schema or Dart validators. |
| Rate limiting | Add per-IP rate limiting at the load balancer or Serverpod middleware level. |
| CORS | Configure `Access-Control-Allow-Origin` for the Flutter app domain. |
| Secrets management | Use Docker secrets or a vault (e.g., HashiCorp Vault) for database credentials. |
| HTTPS | Terminate TLS at the load balancer; enforce `Strict-Transport-Security`. |
| Data privacy | Encrypt PII (phone numbers, locations) at rest; comply with DPDP Act. |

---

## 8. Performance Considerations

### 8.1 Backend

- **In-memory data:** During development, all queries are O(n) over small lists (< 20 items). Negligible latency.
- **Database indexes:** Production schema includes indexes on `crops(season)`, `crops(category)`, `market_prices(crop_name)`, `market_prices(state, district)`, and a GIN full-text search index on `crops(name || description)`.
- **Connection pooling:** `DatabasePoolManager` manages a pool of PostgreSQL connections to avoid per-request connection overhead.

### 8.2 Frontend

- **Stateless rebuilds:** Widgets use `const` constructors wherever possible to skip unnecessary rebuilds.
- **Efficient lists:** Community posts and crop lists use `ListView.builder` for lazy rendering.
- **Chart optimization:** `fl_chart` bar charts are only rendered when the Market tab is active; data is cached in the screen state.

### 8.3 Scalability Notes

| Bottleneck | Mitigation |
|---|---|
| In-memory data limits | Migrate all endpoints to PostgreSQL queries before scaling beyond 100 crops. |
| Single server instance | Deploy multiple Serverpod instances behind a load balancer. |
| PostgreSQL single node | Use read replicas for market price queries; partition by `arrival_date`. |
| Flutter app bundle size | Tree-shake unused assets; use deferred loading for non-critical screens. |

---

## 9. Project Structure

```
HACKATHON 6/
├── README.md
├── docker-compose.yml
├── docs/
│   ├── TECHNICAL_ARCHITECTURE.md   ← this file
│   ├── DATABASE_SCHEMA.sql
│   ├── DEPLOYMENT_GUIDE.md
│   ├── DATA_SOURCES.md
│   ├── TESTING.md
│   └── CHANGELOG.md
├── cropwise_server/
│   ├── bin/main.dart
│   ├── lib/src/
│   │   ├── generated/
│   │   │   ├── crop.dart
│   │   │   ├── crop_endpoints.dart
│   │   │   ├── market_price.dart
│   │   │   ├── community_endpoints.dart
│   │   │   ├── rest_handler.dart
│   │   │   ├── database_helper.dart
│   │   │   └── migrations/
│   │   │       └── 001_init_schema.dart
│   │   └── protocol/
│   │       └── crop_protocol.dart
│   ├── pubspec.yaml
│   ├── serverpod.yaml
│   └── test/
│       └── crop_endpoints_test.dart
└── cropwise_flutter/
    ├── lib/
    │   ├── main.dart
    │   ├── models/
    │   ├── services/
    │   ├── screens/
    │   └── widgets/
    ├── pubspec.yaml
    └── test/
        └── app_test.dart
```

---

## 10. Glossary

| Term | Definition |
|---|---|
| **Mandi** | Indian agricultural wholesale market where farmers sell produce. |
| **Quintal** | Metric unit of 100 kg, standard for Indian agricultural trade. |
| **Rabi** | Winter crop season in India (sown Oct-Dec, harvested Mar-Apr). |
| **Kharif** | Monsoon crop season in India (sown Jun-Jul, harvested Sep-Oct). |
| **Modal price** | The most frequently traded price at a mandi on a given day. |
| **Serverpod** | A Dart framework for building scalable backend servers and Flutter clients. |
