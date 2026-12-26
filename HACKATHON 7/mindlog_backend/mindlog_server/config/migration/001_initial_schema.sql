CREATE TABLE IF NOT EXISTS journal_entries (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(128) NOT NULL,
    content TEXT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    updated_at TIMESTAMP NOT NULL DEFAULT now(),
    tags TEXT[] DEFAULT '{}',
    mood VARCHAR(32),
    synced BOOLEAN DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_journal_user ON journal_entries(user_id, created_at DESC);

CREATE TABLE IF NOT EXISTS mood_logs (
    id VARCHAR(36) PRIMARY KEY,
    user_id VARCHAR(128) NOT NULL,
    mood VARCHAR(32) NOT NULL,
    intensity INTEGER NOT NULL DEFAULT 5,
    note TEXT,
    logged_at TIMESTAMP NOT NULL DEFAULT now(),
    synced BOOLEAN DEFAULT false
);

CREATE INDEX IF NOT EXISTS idx_mood_user ON mood_logs(user_id, logged_at DESC);

CREATE TABLE IF NOT EXISTS users (
    id VARCHAR(36) PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    name VARCHAR(255) NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT now(),
    last_active TIMESTAMP
);

CREATE TABLE IF NOT EXISTS sync_metadata (
    user_id VARCHAR(128) PRIMARY KEY,
    last_sync TIMESTAMP NOT NULL,
    device_id VARCHAR(255)
);
