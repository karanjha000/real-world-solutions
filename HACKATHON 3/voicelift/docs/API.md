# VoiceLift — API Documentation

## Base URL
Production: `https://<serverpod-cloud-url>` (to be configured after deployment)
Development: `http://10.0.2.2:8080`

## Endpoints

### GET /api/scan/languages
Returns list of supported languages for OCR and TTS.

**Response 200:**
```json
[
  {"code": "en", "name": "English", "nativeName": "English"},
  {"code": "hi", "name": "Hindi", "nativeName": "हिन्दी"},
  {"code": "es", "name": "Spanish", "nativeName": "Español"},
  {"code": "fr", "name": "French", "nativeName": "Français"},
  {"code": "ar", "name": "Arabic", "nativeName": "العربية"},
  {"code": "zh", "name": "Chinese", "nativeName": "中文"}
]
```

### POST /api/scan/process-image
Process an image for OCR text extraction.

**Request:**
```json
{
  "imageData": "base64-encoded-image",
  "language": "en"
}
```

**Response 200:**
```json
{
  "id": "uuid-v4",
  "text": "Extracted text content...",
  "language": "en",
  "confidence": 0.88,
  "createdAt": "2026-01-01T00:00:00Z"
}
```

**Errors:**
- 400: Invalid image or language
- 500: Server error

### GET /api/history/list
Get scan history for a user.

**Query Params:**
- `userId` (optional): User identifier
- `limit` (optional): Max results (default: 50)

**Response 200:**
```json
[
  {
    "id": "uuid",
    "text": "Scanned text...",
    "language": "en",
    "confidence": 0.88,
    "createdAt": "2026-01-01T00:00:00Z"
  }
]
```

### POST /api/history/save
Save a scan result.

**Request:**
```json
{
  "id": "uuid",
  "text": "Extracted text",
  "language": "en",
  "confidence": 0.88,
  "createdAt": "2026-01-01T00:00:00Z"
}
```

**Response 200:** Same as request body.

### POST /api/history/delete
Delete a scan by ID.

**Request:**
```json
{"id": "uuid"}
```

**Response 200:** `{"success": true, "message": "Scan deleted"}`

### POST /api/history/clear
Clear all history for a user.

**Request:**
```json
{"userId": "user-id"}
```

**Response 200:** `{"success": true, "message": "History cleared"}`
