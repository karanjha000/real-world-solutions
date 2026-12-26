#!/bin/bash
# MediTrack AI - Serverpod Cloud Deployment Script

echo "=== MediTrack AI Backend Deployment ==="
echo ""

# Check for required environment variables
if [ -z "$DATABASE_URL" ]; then
    echo "ERROR: DATABASE_URL environment variable not set"
    echo "Set it with: export DATABASE_URL=postgresql://user:pass@host:5432/meditrack"
    exit 1
fi

if [ -z "$AUTH_KEY" ]; then
    echo "ERROR: AUTH_KEY environment variable not set"
    echo "Set it with: export AUTH_KEY=your-secret-key"
    exit 1
fi

echo "Deploying MediTrack AI backend to Serverpod Cloud..."

# Navigate to server directory
cd "$(dirname "$0")/../meditrack_server" || exit 1

# Install dependencies
echo "Installing dependencies..."
dart pub get

# Run database migrations
echo "Running database schema..."
if command -v psql &> /dev/null; then
    psql "$DATABASE_URL" -f config/database/schema.sql
    echo "Database schema applied"
else
    echo "WARNING: psql not found. Please run schema.sql manually:"
    echo "  psql \$DATABASE_URL -f config/database/schema.sql"
fi

# Deploy to Serverpod Cloud
echo "Deploying to Serverpod Cloud..."
serverpod deploy

echo ""
echo "=== Deployment Complete ==="
echo "Backend URL: https://api.meditrackai.com"
echo "Health check: https://api.meditrackai.com/health"
echo ""
echo "Next steps:"
echo "1. Update API_BASE_URL in Flutter app to point to deployed backend"
echo "2. Build and deploy Flutter app"
echo "3. Test all endpoints"
