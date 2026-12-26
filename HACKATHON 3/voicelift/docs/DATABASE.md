# VoiceLift — Database Schema

## Table: scan_records

| Column | Type | Nullable | Description |
|--------|------|----------|-------------|
| id | String (PK) | No | UUID v4 primary key |
| text | Text | No | Extracted OCR text content |
| language | String | No | Language code (en, hi, es, etc.) |
| confidence | Double | No | OCR confidence score (0.0 - 1.0) |
| created_at | DateTime | No | Record creation timestamp |
| user_id | String | Yes | Associated user ID |
| image_path | String | Yes | Optional stored image path |

## Indexes

- Primary key on `id`
- Index on `user_id` for user-specific queries
- Index on `created_at` for chronological ordering

## Migrations

Run via Serverpod CLI:
```bash
serverpod create-migration
serverpod apply-migrations
```

## Connection String
```
postgres://postgres:postgres@localhost:5432/voicelift_db
```

## Notes

- Serverpod ORM handles schema migrations automatically
- `text` column uses PostgreSQL `TEXT` type for unlimited length
- `confidence` stored as `DOUBLE PRECISION`
