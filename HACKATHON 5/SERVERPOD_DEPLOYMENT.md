# Serverpod Cloud Deployment Guide

## Prerequisites
- Serverpod CLI installed: `dart pub global activate serverpod_cli`
- Serverpod Cloud account
- PostgreSQL database (provisioned by Serverpod Cloud)

## Deployment Steps

### 1. Prepare the Server
```bash
cd /d/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 5/soniccart_server

# Install dependencies
dart pub get

# Generate protocol code
serverpod generate
```

### 2. Configure Database
Create `config/development.yaml`:
```yaml
database:
  host: localhost
  port: 5432
  database: soniccart
  username: postgres
  password: your_password
```

### 3. Run Migrations
```bash
dart run bin/main.dart
```

### 4. Deploy to Serverpod Cloud
```bash
# Login
serverpod login

# Deploy
serverpod deploy
```

### 5. Update Flutter App
After deployment, update the `baseUrl` in `api_service.dart`:
```dart
static const String baseUrl = 'https://your-project.serverpod.cloud';
```

## Database Schema

The server includes SQL migrations for:
- users table
- soundscapes table
- favorites table
- Seed data with 8 Gwalior soundscapes

## Environment Variables
- SERVER_HOST=0.0.0.0
- SERVER_PORT=8080

## Health Check
The server provides a health endpoint at `/health` that returns:
```json
{
  "status": "ok",
  "service": "soniccart",
  "timestamp": "2026-12-19T22:46:36.371278"
}
```
