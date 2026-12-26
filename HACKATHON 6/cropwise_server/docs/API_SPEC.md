# CropWise API Specification

**Version:** 1.0.0  
**Base URL:** `http://<host>:8080/api`  
**Protocol:** HTTP/REST + Serverpod Binary Protocol  
**Content-Type:** `application/json` (REST) or `application/x-cropwise-proto` (PB)  
**Authentication:** None (v1); future versions will use JWT / API keys.

---

## Table of Contents

1. [Data Models](#data-models)
2. [Error Codes](#error-codes)
3. [Crop Endpoints](#crop-endpoints)
4. [Market Price Endpoints](#market-price-endpoints)
5. [Community Endpoints](#community-endpoints)
6. [ProtocolBuffer Encoding](#protocolbuffer-encoding)
7. [Serialization Helpers](#serialization-helpers)

---

## Data Models

### Crop

Agricultural crop reference record.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | integer | No | Auto-increment primary key |
| `name` | string | Yes | Crop name (e.g. "Wheat") |
| `category` | string | Yes | Category (e.g. "Cereal", "Pulse", "Cash Crop", "Vegetable", "Oilseed") |
| `season` | string | Yes | Growing season: "Kharif", "Rabi", or "Annual" |
| `avgYieldQuintalPerAcre` | integer | Yes | Average yield in quintals per acre |
| `avgMarketPricePerQuintal` | integer | Yes | Average market price in Rs/quintal |
| `minWaterRequirementMm` | integer | Yes | Minimum water requirement in mm |
| `minTemperatureC` | integer | Yes | Minimum growing temperature in Celsius |
| `maxTemperatureC` | integer | Yes | Maximum growing temperature in Celsius |
| `description` | string | Yes | Free-text description |

### MarketPrice

Daily mandi-level market price record.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | integer | No | Auto-increment primary key |
| `cropName` | string | Yes | Name of the crop |
| `mandiName` | string | Yes | Name of the mandi (market) |
| `state` | string | Yes | State name |
| `district` | string | Yes | District name |
| `minPricePerQuintal` | integer | Yes | Minimum reported price (Rs/quintal) |
| `modalPricePerQuintal` | integer | Yes | Modal (most common) price (Rs/quintal) |
| `maxPricePerQuintal` | integer | Yes | Maximum reported price (Rs/quintal) |
| `priceUnit` | string | Yes | Unit of price (default: "Rs/quintal") |
| `arrivalDate` | string | Yes | Arrival date in ISO-8601 format (YYYY-MM-DD) |
| `commodityGrade` | string | No | Grade of the commodity (e.g. "FAQ", "Medium Staple") |

### Farmer

Registered farmer profile.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | integer | No | Auto-increment primary key |
| `fullName` | string | Yes | Farmer's full name |
| `phoneNumber` | string | Yes | Unique phone number (E.164 preferred) |
| `email` | string | No | Email address |
| `state` | string | Yes | State of residence |
| `district` | string | Yes | District of residence |
| `preferredCrops` | string | No | Comma-separated list of preferred crops |
| `soilType` | string | No | Soil type (e.g. "Alluvial", "Black") |

### AdvisoryRequest

Farmer question submitted for expert advice.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | integer | No | Auto-increment primary key |
| `farmerId` | integer | Yes | Reference to the farmer |
| `cropName` | string | Yes | Crop the question is about |
| `season` | string | Yes | Growing season |
| `question` | string | Yes | The farmer's question text |
| `status` | string | Yes | "pending", "answered", or "closed" |
| `response` | string | No | Expert response text |
| `createdAt` | string | Yes | ISO-8601 timestamp |

### ForumPost

Community forum post by a farmer.

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `id` | integer | No | Auto-increment primary key |
| `authorName` | string | Yes | Display name of the author |
| `title` | string | Yes | Post title |
| `body` | string | Yes | Post body text |
| `tags` | array of string | No | List of tags (e.g. ["organic", "irrigation"]) |
| `likes` | integer | No | Number of likes (default: 0) |
| `createdAt` | string | Yes | ISO-8601 timestamp |

---

## Error Codes

All errors return a JSON body with the following structure:

```json
{
  "code": "ERROR_CODE",
  "message": "Human-readable description",
  "details": {}
}
```

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `BAD_REQUEST` | 400 | Invalid or missing required parameters |
| `NOT_FOUND` | 404 | Requested resource does not exist |
| `UNAUTHORIZED` | 401 | Missing or invalid authentication |
| `VALIDATION_ERROR` | 422 | Parameters present but semantically invalid |
| `SERVER_ERROR` | 500 | Unexpected internal server error |
| `DATABASE_ERROR` | 503 | Database connection or query failure |

---

## Crop Endpoints

### 1. List Crops

```
GET /api/crop/list?seasonFilter={season}
```

Returns all crops, optionally filtered by season.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `seasonFilter` | string | No | Season to filter by (e.g. "Rabi", "Kharif", "Annual"). Case-insensitive. |

**Success Response (200 OK):**

```json
[
  {
    "id": null,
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

**Error Responses:**  
- `400 Bad Request` — if `seasonFilter` is present but not a string.

---

### 2. Get Crop

```
GET /api/crop/get?name={name}
```

Retrieves a single crop by its name.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `name` | string | Yes | Crop name to look up. Case-insensitive. |

**Success Response (200 OK):**

```json
{
  "id": null,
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
```

**Error Responses:**  
- `404 Not Found` — if no crop matches the given name.  
- `400 Bad Request` — if `name` is missing or empty.

---

### 3. Recommend Crops

```
POST /api/crop/recommend
```

Recommends crops that match environmental constraints.

**Request Body:**

```json
{
  "season": "Rabi",
  "availableWaterMm": 300,
  "avgMinTempC": 10,
  "avgMaxTempC": 25
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `season` | string | Yes | Target season ("Rabi", "Kharif", "Annual") |
| `availableWaterMm` | integer | Yes | Available irrigation water in mm |
| `avgMinTempC` | integer | Yes | Expected minimum temperature in Celsius |
| `avgMaxTempC` | integer | Yes | Expected maximum temperature in Celsius |

**Matching Logic:**  
A crop is recommended when:
1. Its season matches the requested season, OR it is "Annual".
2. `minWaterRequirementMm <= availableWaterMm`
3. `avgMinTempC >= crop.minTemperatureC`
4. `avgMaxTempC <= crop.maxTemperatureC`

**Success Response (200 OK):**

```json
[
  {
    "name": "Mustard",
    "minWaterRequirementMm": 250,
    "minTemperatureC": 10,
    "maxTemperatureC": 25,
    ...
  }
]
```

**Error Responses:**  
- `400 Bad Request` — if any required field is missing or not a valid integer.  
- `422 Validation Error` — if `availableWaterMm` is negative or `avgMinTempC > avgMaxTempC`.

---

### 4. Search Crops

```
GET /api/crop/search?q={query}
```

Full-text search across crop names, categories, and descriptions.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `q` | string | Yes | Search term. Case-insensitive. |

**Success Response (200 OK):**

```json
[
  {
    "name": "Wheat",
    "category": "Cereal",
    "description": "Staple cereal...",
    ...
  }
]
```

**Error Responses:**  
- `400 Bad Request` — if `q` is missing or empty.

---

## Market Price Endpoints

### 5. Get Market Prices

```
GET /api/market/prices?cropName={name}&state={state}&district={district}
```

Returns market price records, optionally filtered.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `cropName` | string | No | Filter by crop name (case-insensitive) |
| `state` | string | No | Filter by state name (case-insensitive) |
| `district` | string | No | Filter by district name (case-insensitive) |

Filters are AND-combined. Returns all records if no filters are provided.

**Success Response (200 OK):**

```json
[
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
]
```

**Error Responses:**  
- `400 Bad Request` — if any parameter is present but not a string.

---

### 6. Compare Crop Prices

```
GET /api/market/compare?cropName={name}
```

Compares prices for a specific crop across all mandis.

**Query Parameters:**

| Parameter | Type | Required | Description |
|-----------|------|----------|-------------|
| `cropName` | string | Yes | Crop name to compare (case-insensitive) |

**Success Response (200 OK):**

```json
[
  {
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
]
```

**Error Responses:**  
- `400 Bad Request` — if `cropName` is missing or empty.  
- `404 Not Found` — if the crop is not present in market data (returns empty array in v1).

---

### 7. Get Available Crops

```
GET /api/market/crops
```

Returns a sorted list of unique crop names present in market data.

**Success Response (200 OK):**

```json
[
  "Chickpea",
  "Cotton",
  "Maize",
  "Mustard",
  "Onion",
  "Potato",
  "Rice",
  "Soybean",
  "Sugarcane",
  "Wheat"
]
```

---

## Community Endpoints

### 8. List Forum Posts

```
GET /api/community/posts
```

Returns all forum posts, newest first.

**Success Response (200 OK):**

```json
[
  {
    "id": 1,
    "authorName": "Ravi Kumar",
    "title": "Organic farming tips",
    "body": "Here are my tips...",
    "tags": ["organic", "tips"],
    "likes": 3,
    "createdAt": "2026-01-15T10:30:00Z"
  }
]
```

---

### 9. Create Forum Post

```
POST /api/community/posts
```

Creates a new forum post.

**Request Body:**

```json
{
  "authorName": "Ravi Kumar",
  "title": "Organic farming tips",
  "body": "Here are my tips for organic farming...",
  "tags": ["organic", "tips"]
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `authorName` | string | Yes | Display name of the author |
| `title` | string | Yes | Post title |
| `body` | string | Yes | Post body text |
| `tags` | array of string | No | List of tags |

**Success Response (201 Created):**

```json
{
  "id": 1,
  "authorName": "Ravi Kumar",
  "title": "Organic farming tips",
  "body": "Here are my tips...",
  "tags": ["organic", "tips"],
  "likes": 0,
  "createdAt": "2026-01-15T10:30:00.000Z"
}
```

**Error Responses:**  
- `400 Bad Request` — if `authorName`, `title`, or `body` is missing or empty.

---

### 10. Like Forum Post

```
POST /api/community/posts/{postId}/like
```

Likes or un-likes a forum post.  Likes are tracked per user to prevent
duplicate likes.

**Request Body:**

```json
{
  "userId": "user-123"
}
```

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `userId` | string | Yes | Unique identifier for the user (phone, UUID, etc.) |

**Success Response (200 OK):**

```json
{
  "id": 1,
  "authorName": "Ravi Kumar",
  "title": "Organic farming tips",
  "body": "Here are my tips...",
  "tags": ["organic", "tips"],
  "likes": 1,
  "createdAt": "2026-01-15T10:30:00.000Z"
}
```

**Error Responses:**  
- `404 Not Found` — if the post ID does not exist.  
- `400 Bad Request` — if `userId` is missing or empty.

---

## ProtocolBuffer Encoding

For binary wire format, all model types are serialized using
ProtocolBuffer-style tags.  See the `.pb.dart` files for encoding details:

- [`crop.pb.dart`](../lib/src/generated/crop.pb.dart)
- [`market_price.pb.dart`](../lib/src/generated/market_price.pb.dart)
- [`crop_endpoints.pb.dart`](../lib/src/generated/crop_endpoints.pb.dart)
- [`community_endpoints.pb.dart`](../lib/src/generated/community_endpoints.pb.dart)

**MIME type for PB payloads:** `application/x-cropwise-proto`  
**Protocol version:** `1`

---

## Serialization Helpers

The protocol module [`lib/src/protocol/crop_protocol.dart`](../lib/src/protocol/crop_protocol.dart)
provides the `CropWiseProtocolSerializer` utility class with static methods
for converting between JSON strings and Dart objects:

```dart
// Crop JSON round-trip
String json = CropWiseProtocolSerializer.cropToJson(crop);
Crop crop = CropWiseProtocolSerializer.cropFromJson(json);

// MarketPrice JSON round-trip
String json = CropWiseProtocolSerializer.marketPriceToJson(marketPrice);
MarketPrice mp = CropWiseProtocolSerializer.marketPriceFromJson(json);

// Envelope serialization
ProtocolEnvelope<dynamic> env = ProtocolEnvelope<dynamic>(
  version: 1,
  type: 'crop',
  data: crop,
);
String envelopeJson = CropWiseProtocolSerializer.envelopeToJson(env);
```

---

## Database Schema

See [`lib/src/generated/migrations/001_init_schema.dart`](../lib/src/generated/migrations/001_init_schema.dart)
for the complete DDL.  Key tables:

| Table | Description |
|-------|-------------|
| `crops` | Crop reference data |
| `market_prices` | Mandi-level daily prices |
| `farmers` | Registered farmer profiles |
| `advisory_requests` | Farmer advisory questions and responses |
