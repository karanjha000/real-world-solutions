# SonicCart API Documentation

## Base URL
```
Production: https://soniccart.serverpod.cloud
Development: http://10.0.2.2:8080
Local: http://localhost:8080
```

## Authentication
All endpoints require authentication except where noted. Authentication is handled via email-based user identification.

---

## Endpoints

### 1. Get Nearby Soundscapes

Retrieve soundscapes near a geographic location.

**Endpoint:** `GET /api/soundscapes/nearby`

**Parameters:**
- `lat` (double, required) - Latitude of center point
- `lng` (double, required) - Longitude of center point
- `radiusKm` (double, optional) - Search radius in kilometers (default: 10)
- `limit` (int, optional) - Maximum results to return (default: 50)

**Example Request:**
```
GET /api/soundscapes/nearby?lat=26.2124&lng=78.1778&radiusKm=5&limit=20
```

**Example Response:**
```json
[
  {
    "id": 1,
    "userId": 1,
    "latitude": 26.2183,
    "longitude": 78.1828,
    "label": "street_noise",
    "confidence": 0.92,
    "decibelLevel": 72.5,
    "durationSeconds": 5.0,
    "description": "Busy intersection near Dashmesh Nagar",
    "tags": ["traffic", "loud"],
    "recordedAt": "2026-12-19T10:30:00.000Z",
    "city": "Gwalior",
    "upvotes": 12,
    "createdAt": "2026-12-19T10:30:00.000Z"
  }
]
```

**Status Codes:**
- 200 OK - Success
- 400 Bad Request - Invalid parameters
- 500 Internal Server Error

---

### 2. Create Soundscape

Create a new soundscape recording.

**Endpoint:** `POST /api/soundscapes/create`

**Headers:**
- Content-Type: application/json

**Request Body:**
```json
{
  "userId": 1,
  "latitude": 26.2124,
  "longitude": 78.1778,
  "label": "music",
  "confidence": 0.95,
  "decibelLevel": 65.0,
  "durationSeconds": 12.0,
  "description": "Live qawwali at local cafe",
  "tags": ["music", "cultural"],
  "city": "Gwalior",
  "upvotes": 0
}
```

**Example Response:**
```json
{
  "id": 9,
  "userId": 1,
  "latitude": 26.2124,
  "longitude": 78.1778,
  "label": "music",
  "confidence": 0.95,
  "decibelLevel": 65.0,
  "durationSeconds": 12.0,
  "description": "Live qawwali at local cafe",
  "tags": ["music", "cultural"],
  "recordedAt": "2026-12-19T12:00:00.000Z",
  "city": "Gwalior",
  "upvotes": 0,
  "createdAt": "2026-12-19T12:00:00.000Z"
}
```

**Status Codes:**
- 200 OK - Soundscape created
- 400 Bad Request - Invalid data
- 500 Internal Server Error

---

### 3. Upvote Soundscape

Upvote a soundscape recording.

**Endpoint:** `POST /api/soundscapes/{id}/upvote`

**Parameters:**
- `id` (int, path) - Soundscape ID to upvote

**Example Request:**
```
POST /api/soundscapes/1/upvote
```

**Example Response:**
```json
{
  "success": true,
  "upvotes": 13
}
```

**Status Codes:**
- 200 OK - Upvote recorded
- 404 Not Found - Soundscape not found
- 500 Internal Server Error

---

### 4. Get Label Distribution

Get distribution of sound types across all recordings.

**Endpoint:** `GET /api/analytics/labels`

**Example Request:**
```
GET /api/analytics/labels
```

**Example Response:**
```json
{
  "quiet_ambient": 15,
  "street_noise": 23,
  "music": 18,
  "nature_birds": 12,
  "market_chaos": 8,
  "religious_chants": 5,
  "construction_noise": 6,
  "water_flow": 9
}
```

**Status Codes:**
- 200 OK - Success
- 500 Internal Server Error

---

### 5. Get or Create User

Get existing user or create new one.

**Endpoint:** `POST /api/users/getOrCreate`

**Headers:**
- Content-Type: application/json

**Request Body:**
```json
{
  "email": "user@example.com",
  "displayName": "John Doe"
}
```

**Example Response:**
```json
{
  "id": 1,
  "email": "user@example.com",
  "displayName": "John Doe",
  "createdAt": "2026-12-19T08:00:00.000Z",
  "isActive": true
}
```

**Status Codes:**
- 200 OK - User retrieved or created
- 400 Bad Request - Invalid email or name
- 500 Internal Server Error

---

## Data Models

### Soundscape
```typescript
{
  id: number
  userId: number
  latitude: number
  longitude: number
  label: string          // One of: quiet_ambient, street_noise, music, nature_birds, market_chaos, religious_chants, construction_noise, water_flow
  confidence: number     // 0.0 to 1.0
  decibelLevel: number   // Optional, in dB
  durationSeconds: number
  description: string    // Optional
  tags: string[]
  recordedAt: string     // ISO 8601 timestamp
  city: string           // Optional
  upvotes: number
  createdAt: string      // ISO 8601 timestamp
}
```

### User
```typescript
{
  id: number
  email: string
  displayName: string
  createdAt: string      // ISO 8601 timestamp
  isActive: boolean
}
```

## Error Handling

All errors return a consistent format:

```json
{
  "error": {
    "code": "INVALID_REQUEST",
    "message": "Description of the error",
    "details": {}
  }
}
```

**Error Codes:**
- `INVALID_REQUEST` - Bad request parameters
- `NOT_FOUND` - Resource not found
- `INTERNAL_ERROR` - Server error
- `UNAUTHORIZED` - Authentication required
- `RATE_LIMIT_EXCEEDED` - Too many requests

## Rate Limiting

- 100 requests per minute per IP
- 1000 requests per hour per authenticated user

## CORS

CORS is enabled for all origins in development. In production, restrict to your app domains.

## Versioning

API version is included in the URL path: `/api/v1/...`

Current version: v1
