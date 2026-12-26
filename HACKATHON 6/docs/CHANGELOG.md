# CropWise — Changelog

All notable changes to the CropWise project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

---

## [1.0.0] — 2026-01-15

### Added

**Backend (`cropwise_server`):**
- Serverpod 3.5+ server with 2 endpoint classes: `CropEndpoints` and `CommunityEndpoints`
- 9 REST API routes: `/crop/list`, `/crop/get`, `/crop/recommend`, `/crop/search`, `/market/prices`, `/market/compare`, `/market/crops`
- `RestHandler` for HTTP-to-endpoint translation
- 10 in-memory crop reference records (Wheat, Rice, Maize, Cotton, Sugarcane, Soybean, Mustard, Potato, Onion, Chickpea)
- 10 in-memory market price records across 8 mandis in 4 states
- 10 in-memory community posts with realistic farmer content
- `DatabaseHelper` class for PostgreSQL connection management, migration execution, and data seeding
- Migration `001_init_schema.dart` creating 6 tables with indexes and triggers
- Model serialization for `Crop` and `MarketPrice` (Serverpod `SerializableEntity` + JSON)
- Protocol definition file (`crop_protocol.dart`) with envelope types and error codes

**Frontend (`cropwise_flutter`):**
- Flutter 3.24+ app with Material 3 design system
- 6 bottom navigation tabs: Home, Crops, Market, Advisory, Search, Community, About
- Crop Encyclopedia screen with season filter tabs (All, Rabi, Kharif)
- Market Intelligence screen with price listing and `fl_chart` bar chart comparison
- Advisory screen with form inputs (season, water, min/max temp) and recommendation display
- Full-text search screen with `SearchBar` widget
- Community feed screen with post cards and like/unlike interaction
- About screen with version and tech stack info
- Reusable widgets: `CropDetailCard`, `PriceComparisonCard`, `StatCard`
- `ApiClient` singleton for HTTP communication with configurable base URL
- Model classes: `Crop`, `MarketPrice`, `AdvisoryResult` with `fromJson`/`toJson`
- `AppConstants` for centralized configuration

**Documentation:**
- `TECHNICAL_ARCHITECTURE.md` — Complete system architecture document
- `DATABASE_SCHEMA.sql` — Full PostgreSQL schema with indexes, constraints, triggers, views, and seed data
- `DEPLOYMENT_GUIDE.md` — Step-by-step deployment for local, Docker, and Serverpod Cloud
- `DATA_SOURCES.md` — Data source inventory with limitations and production recommendations
- `TESTING.md` — Backend and Flutter test strategies with manual testing checklist
- `CHANGELOG.md` — This file

**Infrastructure:**
- `docker-compose.yml` — PostgreSQL 15 container with health check and persistent volume
- Environment variable configuration for `DATABASE_PASSWORD`

**Testing:**
- 46 backend unit tests covering all endpoint methods, edge cases, and input sanitization
- 22 Flutter widget and model tests covering UI rendering, navigation, and JSON serialization

---

## [Unreleased] — Planned for v1.1.0

### Planned

- Farmer registration and authentication (phone OTP)
- Expert advisory request/response workflow
- Real-time price integration via Agmarknet API
- Weather API integration for auto-filled advisory inputs
- Push notifications for price alerts
- Offline mode with local SQLite cache
- Crop rotation planner
- Regional crop recommendations (state/district aware)
- Multi-language support (Hindi, regional languages)

---

## Version History

| Version | Date | Description |
|---|---|---|
| 1.0.0 | 2026-01-15 | Hackathon 6 initial release |
| 0.1.0 | 2026-01-10 | Prototype with in-memory data |
| 0.0.1 | 2026-01-05 | Project scaffolding |
