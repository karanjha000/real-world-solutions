# VoiceLift — Deployment Guide

## Prerequisites
- Flutter SDK 3.16+
- Dart SDK 3.0+
- Serverpod CLI 1.1+
- PostgreSQL 14+
- Serverpod Cloud account

## Backend Deployment to Serverpod Cloud

1. **Authenticate with Serverpod Cloud:**
   ```bash
   serverpod login
   ```

2. **Navigate to server directory:**
   ```bash
   cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 3/voicelift/server
   ```

3. **Generate protocol code:**
   ```bash
   serverpod generate
   ```

4. **Deploy to Serverpod Cloud:**
   ```bash
   serverpod deploy
   ```

5. **Update environment variables** in Serverpod Cloud dashboard:
   - `DB_PASSWORD`: Set PostgreSQL password
   - `SERVERPOD_URL`: Update with production URL

## Flutter Client Build

1. **Install dependencies:**
   ```bash
   cd D:/LENOVO/DOWNLOAD/HACKATHON/HACKATHON\ 3/voicelift/client
   flutter pub get
   ```

2. **Configure `.env` with production URL:**
   ```
   SERVERPOD_URL=https://your-serverpod-cloud-url
   ```

3. **Build release APK:**
   ```bash
   flutter build apk --release
   ```

4. **Build release app bundle (for Play Store):**
   ```bash
   flutter build appbundle --release
   ```

## Verification Checklist

- [ ] Backend deployed and accessible at production URL
- [ ] Database migrations applied
- [ ] `/api/scan/languages` returns 200
- [ ] `/api/scan/process-image` returns ScanResult
- [ ] Flutter app connects to production backend
- [ ] Camera permission works on device
- [ ] OCR extracts text from printed documents
- [ ] TTS reads extracted text aloud
- [ ] Scan history persists and syncs
