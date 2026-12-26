-- Migration 002: Add mood_score column for analytics
ALTER TABLE mood_logs ADD COLUMN IF NOT EXISTS mood_score NUMERIC(3,2) DEFAULT 5.00;

CREATE INDEX IF NOT EXISTS idx_mood_user_date ON mood_logs(user_id, DATE(logged_at));

-- Migration 002: Add sentiment column to journal_entries
ALTER TABLE journal_entries ADD COLUMN IF NOT EXISTS sentiment NUMERIC(3,2);

-- Pre-populate mood scores
UPDATE mood_logs SET mood_score = CASE
    WHEN mood = 'happy' THEN 9.0
    WHEN mood = 'excited' THEN 8.5
    WHEN mood = 'calm' THEN 7.0
    WHEN mood = 'neutral' THEN 5.5
    WHEN mood = 'anxious' THEN 4.0
    WHEN mood = 'sad' THEN 2.5
    ELSE 5.0
END WHERE mood_score IS NULL;
