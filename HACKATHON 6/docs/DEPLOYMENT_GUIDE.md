# CropWise Backend — Deployment Guide

**Version:** 1.0.0
**Hackathon:** Flutter Gwalior Hackathon 6
**Tech Stack:** Serverpod (Dart) · PostgreSQL 15 · Docker · Serverpod Cloud

---

## Table of Contents

1. [Prerequisites](#1-prerequisites)
2. [Quick Start (Docker Compose)](#2-quick-start-docker-compose)
3. [Serverpod Cloud Deployment](#3-serverpod-cloud-deployment)
4. [Environment Variables](#4-environment-variables)
5. [Production Docker Compose](#5-production-docker-compose)
6. [Database Schema](#6-database-schema)
7. [Testing](#7-testing)
8. [Troubleshooting](#8-troubleshooting)

---

## 1. Prerequisites

| Tool | Minimum Version | Purpose |
|------|----------------|---------|
| **Dart SDK** | 3.5.0+ | Serverpod backend language |
| **Flutter SDK** | 3.24.0+ | Mobile app framework |
| **PostgreSQL** | 15+ | Production database |
| **Docker** | 24.0+ | Containerized PostgreSQL |
| **Docker Compose** | 2.20+ | Multi-container orchestration |

### 1.1 Verify Installation

```bash
dart --version    # Dart SDK 3.5.0+
flutter --version  # Flutter 3.24.0+
docker --version   # Docker 24.0+
docker compose version  # Docker Compose 2.20+
```

---

## 2. Quick Start (Docker Compose)

The fastest way to get the full stack running locally is via Docker Compose.

### 2.1 Start PostgreSQL

```bash
# From the project root:
docker compose up -d

# Verify PostgreSQL is running:
docker compose ps

# Expected output:
# cropwise-db    ... Up (healthy)
```

This starts PostgreSQL 15 with:
- Database name: `cropwise`
- User: `postgres`
- Password: `cropwise_password` (override with `DATABASE_PASSWORD` env var)
- Port: `127.0.0.1:5432`
- Persistent volume: `cropwise_db_data`

### 2.2 Initialize Database Schema

```bash
# Execute schema and seed data:
docker exec -i cropwise-db psql -U postgres -d cropwise < docs/init_schema.sql

# Verify data:
docker exec cropwise-db psql -U postgres -d cropwise -c "SELECT count(*) FROM crops;"
```

### 2.3 Run Serverpod Backend

```bash
cd cropwise_server
dart pub get
dart run bin/main.dart
```

Expected output:
```
Server started on http://localhost:8080
Endpoints available at:
  - http://localhost:8080/api/crop/list
  - http://localhost:8080/api/crop/get
  - http://localhost:8080/api/crop/recommend
  - http://localhost:8080/api/crop/search
  - http://localhost:8080/api/market/list
  - http://localhost:8080/api/market/compare
  - http://localhost:8080/api/community/posts
```

### 2.4 Stop PostgreSQL

```bash
docker compose down          # Stop (keeps data)
docker compose down -v       # Stop and remove data volume (fresh start)
```

---

## 3. Serverpod Cloud Deployment

Serverpod Cloud is Anthropic's managed deployment platform for Serverpod applications.

### 3.1 Prerequisites

- Serverpod CLI installed: `dart pub global activate serverpod_cli`
- Logged into Serverpod Cloud: `serverpod login`
- Docker installed locally for building images

### 3.2 Configure serverpod.yaml

The server configuration is in [serverpod.yaml](serverpod.yaml):

```yaml
server:
  port: 8080
  publicHost: <your-app>.serverpod.io

database:
  connectionString: 'postgres://postgres:${DATABASE_PASSWORD}@cropwise-db:5432/cropwise'
```

### 3.3 Deploy to Serverpod Cloud

```bash
# Build and push the Docker image:
serverpod build

# Deploy to Serverpod Cloud:
serverpod deploy
```

Serverpod Cloud will:
1. Build the Docker image from the `runtime: docker` configuration
2. Deploy the image to a managed Kubernetes cluster
3. Set up automatic HTTPS with a serverpod.io subdomain
4. Configure health checks and auto-scaling

### 3.4 Environment Variables on Serverpod Cloud

Set these in the Serverpod Cloud dashboard:

| Variable | Value | Description |
|----------|-------|-------------|
| `DATABASE_PASSWORD` | your-secure-password | PostgreSQL password |
| `DATABASE_HOST` | your-postgres-host | PostgreSQL host |
| `DATABASE_PORT` | 5432 | PostgreSQL port |
| `DATABASE_NAME` | cropwise | Database name |
| `DATABASE_USER` | postgres | Database user |

### 3.5 Database Connection on Serverpod Cloud

For Serverpod Cloud, use a managed PostgreSQL service:

**Option A: Serverpod Managed Database**
```bash
serverpod database create
```

**Option B: External PostgreSQL (AWS RDS, Supabase, Neon)**
Update the connection string in your deployed environment:
```
postgres://postgres:password@db.host.com:5432/cropwise
```

---

## 4. Environment Variables

Create a `.env` file in the `cropwise_server` directory:

```bash
# Database
DATABASE_HOST=localhost
DATABASE_PORT=5432
DATABASE_NAME=cropwise
DATABASE_USER=postgres
DATABASE_PASSWORD=cropwise_password

# Serverpod
SERVER_PORT=8080
SERVER_PUBLIC_HOST=localhost:8080

# Application
APP_ENV=development
LOG_LEVEL=info
```

### 4.1 Loading Environment Variables

```bash
# Linux/macOS:
source .env

# Windows PowerShell:
$env:DATABASE_PASSWORD="cropwise_password"

# Or use dart-dotenv package:
dart pub add dart_dotenv
```

---

## 5. Production Docker Compose

For production deployment, use `docker-compose.prod.yml`:

```yaml
services:
  cropwise-db:
    image: postgres:15-alpine
    container_name: cropwise-db
    restart: always
    ports:
      - "127.0.0.1:5432:5432"
    environment:
      POSTGRES_DB: ${DATABASE_NAME:-cropwise}
      POSTGRES_USER: ${DATABASE_USER:-postgres}
      POSTGRES_PASSWORD: ${DATABASE_PASSWORD}
    volumes:
      - cropwise_db_data:/var/lib/postgresql/data
    networks:
      - cropwise-network
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U postgres -d cropwise"]
      interval: 5s
      timeout: 3s
      retries: 5
    deploy:
      resources:
        limits:
          cpus: '1.0'
          memory: 1G

  cropwise-backend:
    build:
      context: ./cropwise_server
      dockerfile: Dockerfile
    container_name: cropwise-backend
    restart: always
    ports:
      - "127.0.0.1:8080:8080"
    environment:
      DATABASE_HOST: cropwise-db
      DATABASE_PORT: 5432
      DATABASE_NAME: cropwise
      DATABASE_USER: postgres
      DATABASE_PASSWORD: ${DATABASE_PASSWORD}
      SERVER_PORT: 8080
      APP_ENV: production
    depends_on:
      cropwise-db:
        condition: service_healthy
    networks:
      - cropwise-network
    healthcheck:
      test: ["CMD-SHELL", "curl -f http://localhost:8080/health"]
      interval: 30s
      timeout: 10s
      retries: 3
    deploy:
      resources:
        limits:
          cpus: '2.0'
          memory: 2G

volumes:
  cropwise_db_data:
    driver: local

networks:
  cropwise-network:
    driver: bridge
```

### 5.1 Backend Dockerfile

```dockerfile
# Use official Dart SDK image
FROM dart:stable AS build

WORKDIR /app

# Copy pubspec and resolve dependencies
COPY pubspec.yaml .
RUN dart pub get

# Copy source code
COPY . .

# Build the server
RUN dart compile bin/main.dart -o bin/server

# Runtime image
FROM dart:stable-slim

WORKDIR /app
COPY --from=build /app/bin/server /app/server
COPY --from=build /app/.dart_tool/package_config.json /app/.dart_tool/package_config.json
COPY --from=build /app/lib /app/lib

EXPOSE 8080
CMD ["/app/server"]
```

### 5.2 Deploy Production Stack

```bash
# Start all services:
docker compose -f docker-compose.prod.yml up -d

# Check status:
docker compose -f docker-compose.prod.yml ps

# View logs:
docker compose -f docker-compose.prod.yml logs -f cropwise-backend
```

---

## 6. Database Schema

### 6.1 Tables

#### crops
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL | Primary key |
| name | VARCHAR(100) | Crop name (unique) |
| category | VARCHAR(50) | Cereal, Pulse, Vegetable, etc. |
| season | VARCHAR(20) | Rabi, Kharif, Annual |
| avg_yield_quintal_per_acre | DECIMAL(10,2) | Average yield |
| avg_market_price_per_quintal | DECIMAL(10,2) | Average market price |
| min_water_requirement_mm | DECIMAL(10,2) | Water requirement |
| optimal_temp_min | DECIMAL(5,2) | Minimum optimal temperature |
| optimal_temp_max | DECIMAL(5,2) | Maximum optimal temperature |
| ph_min | DECIMAL(4,2) | Minimum soil pH |
| ph_max | DECIMAL(4,2) | Maximum soil pH |
| description | TEXT | Crop description |
| created_at | TIMESTAMP | Creation timestamp |
| updated_at | TIMESTAMP | Last update timestamp |

#### market_prices
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL | Primary key |
| crop_name | VARCHAR(100) | Crop name |
| mandi_name | VARCHAR(200) | Market name |
| state | VARCHAR(100) | State |
| district | VARCHAR(100) | District |
| arrival_date | DATE | Price date |
| min_price_per_quintal | DECIMAL(10,2) | Minimum price |
| max_price_per_quintal | DECIMAL(10,2) | Maximum price |
| modal_price_per_quintal | DECIMAL(10,2) | Modal price |

#### community_posts
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL | Primary key |
| author_name | VARCHAR(100) | Author name |
| author_village | VARCHAR(200) | Village/city |
| title | VARCHAR(500) | Post title |
| content | TEXT | Post content |
| crop_tag | VARCHAR(100) | Associated crop |
| likes | INTEGER | Like count |
| pinned | BOOLEAN | Pinned status |
| created_at | TIMESTAMP | Creation timestamp |

#### weather_data
| Column | Type | Description |
|--------|------|-------------|
| id | SERIAL | Primary key |
| location | VARCHAR(200) | Location name |
| temperature_min | DECIMAL(5,2) | Minimum temperature |
| temperature_max | DECIMAL(5,2) | Maximum temperature |
| rainfall_mm | DECIMAL(10,2) | Rainfall amount |
| humidity_percent | DECIMAL(5,2) | Humidity percentage |

### 6.2 Indexes

```sql
CREATE INDEX idx_crops_name ON crops(name);
CREATE INDEX idx_crops_season ON crops(season);
CREATE INDEX idx_market_prices_crop ON market_prices(crop_name);
CREATE INDEX idx_market_prices_state ON market_prices(state);
CREATE INDEX idx_community_posts_crop_tag ON community_posts(crop_tag);
```

---

## 7. Testing

### 7.1 Run Unit Tests

```bash
cd cropwise_server
dart test
```

### 7.2 Run Flutter Tests

```bash
cd cropwise_flutter
flutter test
```

### 7.3 Test API Endpoints

```bash
# List all crops:
curl http://localhost:8080/api/crop/list

# Get specific crop:
curl http://localhost:8080/api/crop/get?name=Wheat

# Search crops:
curl http://localhost:8080/api/crop/search?q=rice

# Recommend crops:
curl -X POST http://localhost:8080/api/crop/recommend \
  -H "Content-Type: application/json" \
  -d '{"season":"Rabi","availableWaterMm":500,"avgMinTempC":10,"avgMaxTempC":25}'

# Get market prices:
curl http://localhost:8080/api/market/list?crop=Wheat

# Get available crops:
curl http://localhost:8080/api/market/crops
```

---

## 8. Troubleshooting

### 8.1 PostgreSQL Connection Issues

```bash
# Check PostgreSQL is running:
docker compose ps

# Check logs:
docker compose logs cropwise-db

# Restart PostgreSQL:
docker compose restart cropwise-db
```

### 8.2 Serverpod Port Conflict

```bash
# Check if port 8080 is in use:
netstat -ano | findstr :8080

# Change port in serverpod.yaml:
server:
  port: 8081
```

### 8.3 Database Migration

To reset the database:

```bash
# Backup first:
docker exec cropwise-db pg_dump -U postgres cropwise > backup.sql

# Drop and recreate:
docker compose down -v
docker compose up -d
docker exec -i cropwise-db psql -U postgres -d cropwise < docs/init_schema.sql
```

### 8.4 Gradle Build Issues (Android)

```bash
# Clean and rebuild:
cd cropwise_flutter/android
./gradlew clean
cd ../..
flutter clean
flutter pub get
flutter build apk --debug
```

### 8.5 Serverpod Cloud Deployment Issues

```bash
# Check deployment status:
serverpod status

# View logs:
serverpod logs

# Rollback to previous version:
serverpod rollback
```

---

## 9. API Documentation

### Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/crop/list` | List all crops, optionally filtered by `?season=Rabi` |
| GET | `/api/crop/get?name={name}` | Get a single crop by name |
| POST | `/api/crop/recommend` | Recommend crops based on climate/water/season |
| GET | `/api/crop/search?q={query}` | Search crops by name, category, or description |
| GET | `/api/market/list?crop={name}&state={state}&district={district}` | List market prices with optional filters |
| GET | `/api/market/compare?crop={name}` | Compare prices across mandis for a crop |
| GET | `/api/market/crops` | Get sorted list of available crops in market |
| GET | `/api/community/posts` | Get community posts |
| POST | `/api/community/posts` | Create a new community post |

### Example Responses

#### GET /api/crop/list
```json
[
  {
    "name": "Wheat",
    "category": "Cereal",
    "season": "Rabi",
    "avgYieldQuintalPerAcre": 20,
    "avgMarketPricePerQuintal": 2125,
    "minWaterRequirementMm": 450,
    "minTemperatureC": 3,
    "maxTemperatureC": 25,
    "description": "Staple cereal for cool dry climates..."
  }
]
```

#### POST /api/crop/recommend
```json
{
  "season": "Rabi",
  "availableWaterMm": 500,
  "avgMinTempC": 10,
  "avgMaxTempC": 25
}
```

Response:
```json
[
  {
    "name": "Wheat",
    "category": "Cereal",
    "matchScore": 95,
    "reason": "Matches Rabi season, suitable water requirements, and optimal temperature range."
  }
]
```

---

## 10. Security Considerations

1. **Database Credentials**: Never commit `DATABASE_PASSWORD` to version control
2. **Network Security**: PostgreSQL should only bind to `127.0.0.1` in development
3. **HTTPS**: Always use HTTPS in production (handled by Serverpod Cloud)
4. **Input Validation**: All API inputs are validated on the server side
5. **CORS**: Configure CORS headers in `serverpod.yaml` for production

---

## 11. Monitoring and Logging

### 11.1 Docker Logs

```bash
# Backend logs:
docker compose logs -f cropwise-backend

# Database logs:
docker compose logs -f cropwise-db
```

### 11.2 Serverpod Cloud Monitoring

Serverpod Cloud provides built-in:
- Request/response metrics
- Error rate monitoring
- Resource utilization (CPU/Memory)
- Log aggregation
- Alert configuration

---

## 12. Maintenance

### 12.1 Database Backups

```bash
# Manual backup:
docker exec cropwise-db pg_dump -U postgres cropwise > backup_$(date +%Y%m%d).sql

# Restore:
docker exec -i cropwise-db psql -U postgres -d cropwise < backup_20260115.sql
```

### 12.2 Updates

```bash
# Update Serverpod:
dart pub global activate serverpod_cli

# Update dependencies:
cd cropwise_server
dart pub upgrade

# Rebuild and redeploy:
serverpod build && serverpod deploy
```

---

*Documentation generated for CropWise — Flutter Gwalior Hackathon 6*
*Last Updated: January 2026*
