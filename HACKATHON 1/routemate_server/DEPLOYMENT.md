# RouteMate Backend - Deployment Guide for Serverpod Cloud

## Prerequisites
1. Serverpod CLI installed
2. Serverpod Cloud account (sign up at https://cloud.serverpod.dev)
3. PostgreSQL database (can use Serverpod Cloud managed DB)

## Deployment Steps

### 1. Authenticate with Serverpod Cloud
```bash
dart pub global activate serverpod_cli
serverpod login
```

### 2. Configure for Production
Edit `config/serverpod.yaml`:
```yaml
server:
  port: 8080
  publicHost: your-project.cloud.serverpod.dev
  publicPort: 8080
  runMode: production

database:
  # Use Serverpod Cloud managed PostgreSQL
  host: your-db-host.serverpod.dev
  port: 5432
  name: routemate
  username: your-username
  password: your-password
```

### 3. Create Cloud Deployment
```bash
serverpod create-cloud-deployment
```

### 4. Deploy
```bash
serverpod deploy
```

### 5. Run Migrations
```bash
dart bin/main.dart migrate up
```

### 6. Verify Deployment
```bash
# Test health endpoint
curl https://your-project.cloud.serverpod.dev/health

# Test API endpoint
curl https://your-project.cloud.serverpod.dev/api/users
```

## Environment Variables (Production)
- DATABASE_HOST
- DATABASE_PORT
- DATABASE_NAME
- DATABASE_USERNAME
- DATABASE_PASSWORD
- SERVER_HOST
- SERVER_PORT
- AUTH_ISSUER
- AUTH_ACCESS_TOKEN_LIFETIME
- AUTH_REFRESH_TOKEN_LIFETIME

## Post-Deployment
1. Update Flutter app API URL in `route_provider.dart`
2. Rebuild Flutter APK
3. Test complete user flow
4. Submit to hackathon
