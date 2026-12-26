-- SonicCart Database Migration 001
CREATE TABLE IF NOT EXISTS users (
  id SERIAL PRIMARY KEY,
  email VARCHAR(255) UNIQUE NOT NULL,
  display_name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  is_active BOOLEAN NOT NULL DEFAULT TRUE
);

-- Migration 002
CREATE TABLE IF NOT EXISTS soundscapes (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  latitude DOUBLE PRECISION NOT NULL,
  longitude DOUBLE PRECISION NOT NULL,
  label VARCHAR(100) NOT NULL,
  confidence DOUBLE PRECISION NOT NULL,
  decibel_level DOUBLE PRECISION,
  duration_seconds DOUBLE PRECISION NOT NULL,
  description TEXT,
  tags TEXT[],
  recorded_at TIMESTAMP NOT NULL,
  city VARCHAR(100),
  upvotes INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_soundscapes_location ON soundscapes(latitude, longitude);
CREATE INDEX IF NOT EXISTS idx_soundscapes_label ON soundscapes(label);
CREATE INDEX IF NOT EXISTS idx_soundscapes_created ON soundscapes(created_at DESC);

-- Migration 003
CREATE TABLE IF NOT EXISTS favorites (
  id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL REFERENCES users(id),
  soundscape_id INTEGER NOT NULL REFERENCES soundscapes(id),
  created_at TIMESTAMP NOT NULL DEFAULT NOW(),
  UNIQUE(user_id, soundscape_id)
);

-- Seed data
INSERT INTO users (email, display_name, created_at, is_active) VALUES
  ('demo@soniccart.app', 'SonicCart Demo', NOW(), TRUE)
  ON CONFLICT (email) DO NOTHING;

INSERT INTO soundscapes (user_id, latitude, longitude, label, confidence, decibel_level, duration_seconds, description, tags, recorded_at, city, upvotes, created_at) VALUES
  (1, 26.2183, 78.1828, 'street_noise', 0.92, 72.5, 5.0, 'Busy intersection near Dashmesh Nagar', '{"traffic","loud"}', NOW() - INTERVAL '1 day', 'Gwalior', 12, NOW() - INTERVAL '1 day'),
  (1, 26.1969, 78.1684, 'quiet_ambient', 0.89, 38.2, 8.0, 'Peaceful evening at Jai Vilas Palace garden', '{"peaceful","nature"}', NOW() - INTERVAL '2 days', 'Gwalior', 24, NOW() - INTERVAL '2 days'),
  (1, 26.2146, 78.1778, 'music', 0.95, 65.0, 12.0, 'Live qawwali at local cafe near Roop Singh Nagar', '{"music","cultural"}', NOW() - INTERVAL '3 days', 'Gwalior', 18, NOW() - INTERVAL '3 days'),
  (1, 26.2012, 78.1743, 'nature_birds', 0.94, 45.8, 15.0, 'Morning birdsong at Tigra Dam area', '{"nature","birds","peaceful"}', NOW() - INTERVAL '4 days', 'Gwalior', 31, NOW() - INTERVAL '4 days'),
  (1, 26.2195, 78.1801, 'market_chaos', 0.87, 81.3, 6.0, 'Busy market area near Gandhi Market', '{"traffic","market","crowd"}', NOW() - INTERVAL '5 days', 'Gwalior', 8, NOW() - INTERVAL '5 days'),
  (1, 26.2081, 78.1705, 'religious_chants', 0.91, 58.0, 20.0, 'Evening aarti at Sas-Bahu Temple', '{"religious","cultural","peaceful"}', NOW() - INTERVAL '6 days', 'Gwalior', 27, NOW() - INTERVAL '6 days'),
  (1, 26.2056, 78.1862, 'construction_noise', 0.85, 88.0, 10.0, 'Construction activity near Thatipur', '{"construction","loud"}', NOW() - INTERVAL '1 week', 'Gwalior', 3, NOW() - INTERVAL '1 week'),
  (1, 26.2178, 78.1654, 'water_flow', 0.93, 52.0, 18.0, 'Stream near Gwalior Fort base', '{"nature","water","peaceful"}', NOW() - INTERVAL '1 week', 'Gwalior', 19, NOW() - INTERVAL '1 week');
