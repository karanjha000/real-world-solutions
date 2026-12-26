-- ============================================================================
-- CropWise — PostgreSQL Database Schema
-- Version: 1.0
-- Database: cropwise
-- PostgreSQL: 15+
-- ============================================================================

-- ---------------------------------------------------------------------------
-- Extension: uuid-ossp for UUID generation (optional, for future use)
-- ---------------------------------------------------------------------------
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ============================================================================
-- TABLE: crops
-- ============================================================================
-- Reference data for agricultural crops. Seeded with 10 major Indian crops.
-- ============================================================================

CREATE TABLE IF NOT EXISTS crops (
    id                       SERIAL PRIMARY KEY,
    name                     VARCHAR(120)   NOT NULL,
    category                 VARCHAR(60)    NOT NULL,
    season                   VARCHAR(30)    NOT NULL CHECK (season IN ('Kharif', 'Rabi', 'Annual')),
    avg_yield_quintal_per_acre INTEGER      NOT NULL DEFAULT 0,
    avg_market_price_per_quintal INTEGER   NOT NULL DEFAULT 0,
    min_water_requirement_mm     INTEGER   NOT NULL DEFAULT 0,
    min_temperature_c            INTEGER   NOT NULL DEFAULT 0,
    max_temperature_c            INTEGER   NOT NULL DEFAULT 0,
    description              TEXT,
    created_at               TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at               TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for crops
CREATE INDEX IF NOT EXISTS idx_crops_season
    ON crops (season);

CREATE INDEX IF NOT EXISTS idx_crops_category
    ON crops (category);

-- GIN index for full-text search across name and description
CREATE INDEX IF NOT EXISTS idx_crops_search
    ON crops USING GIN (to_tsvector('english', name || ' ' || COALESCE(description, '')));

-- Unique constraint: crop names must be distinct
CREATE UNIQUE INDEX IF NOT EXISTS idx_crops_name_unique
    ON crops (LOWER(name));

-- ============================================================================
-- TABLE: market_prices
-- ============================================================================
-- Daily mandi-level price records. Seeded with 10 sample records.
-- ============================================================================

CREATE TABLE IF NOT EXISTS market_prices (
    id                       SERIAL PRIMARY KEY,
    crop_name                VARCHAR(120)   NOT NULL,
    mandi_name               VARCHAR(120)   NOT NULL,
    state                    VARCHAR(60)    NOT NULL,
    district                 VARCHAR(60)    NOT NULL,
    min_price_per_quintal    INTEGER        NOT NULL DEFAULT 0,
    modal_price_per_quintal  INTEGER        NOT NULL DEFAULT 0,
    max_price_per_quintal    INTEGER        NOT NULL DEFAULT 0,
    price_unit               VARCHAR(30)    NOT NULL DEFAULT 'Rs/quintal',
    arrival_date             DATE           NOT NULL,
    commodity_grade          VARCHAR(60),
    created_at               TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key to crops table (soft; allows prices for uncatalogued crops)
    CONSTRAINT fk_market_prices_crop_name
        FOREIGN KEY (crop_name) REFERENCES crops(name)
        ON DELETE RESTRICT ON UPDATE CASCADE,

    -- Price sanity: min <= modal <= max
    CONSTRAINT chk_market_prices_range
        CHECK (min_price_per_quintal <= modal_price_per_quintal
               AND modal_price_per_quintal <= max_price_per_quintal)
);

-- Indexes for market_prices
CREATE INDEX IF NOT EXISTS idx_market_prices_crop_name
    ON market_prices (crop_name);

CREATE INDEX IF NOT EXISTS idx_market_prices_state_district
    ON market_prices (state, district);

CREATE INDEX IF NOT EXISTS idx_market_prices_arrival_date
    ON market_prices (arrival_date);

-- ============================================================================
-- TABLE: farmers
-- ============================================================================
-- Farmer profiles for personalized advisory and community features.
-- ============================================================================

CREATE TABLE IF NOT EXISTS farmers (
    id               SERIAL PRIMARY KEY,
    full_name         VARCHAR(120)   NOT NULL,
    phone_number      VARCHAR(20)    NOT NULL UNIQUE,
    email             VARCHAR(180),
    state             VARCHAR(60)    NOT NULL,
    district          VARCHAR(60)    NOT NULL,
    preferred_crops   TEXT,
    soil_type         VARCHAR(60),
    created_at        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Email format validation (if provided)
    CONSTRAINT chk_farmers_email_format
        CHECK (email IS NULL OR email ~* '^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$')
);

-- Indexes for farmers
CREATE INDEX IF NOT EXISTS idx_farmers_phone
    ON farmers (phone_number);

CREATE INDEX IF NOT EXISTS idx_farmers_state_district
    ON farmers (state, district);

-- ============================================================================
-- TABLE: advisory_requests
-- ============================================================================
-- Farmer-submitted questions for expert crop advice.
-- ============================================================================

CREATE TABLE IF NOT EXISTS advisory_requests (
    id               SERIAL PRIMARY KEY,
    farmer_id         INTEGER       NOT NULL,
    crop_name         VARCHAR(120)  NOT NULL,
    season            VARCHAR(30)   NOT NULL CHECK (season IN ('Kharif', 'Rabi', 'Annual', 'Perennial')),
    question          TEXT          NOT NULL,
    status            VARCHAR(20)   NOT NULL DEFAULT 'pending'
                       CHECK (status IN ('pending', 'answered', 'closed')),
    response          TEXT,
    created_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at        TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key to farmers
    CONSTRAINT fk_advisory_requests_farmer_id
        FOREIGN KEY (farmer_id) REFERENCES farmers(id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- Foreign key to crops (soft)
    CONSTRAINT fk_advisory_requests_crop_name
        FOREIGN KEY (crop_name) REFERENCES crops(name)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

-- Indexes for advisory_requests
CREATE INDEX IF NOT EXISTS idx_advisory_requests_farmer_id
    ON advisory_requests (farmer_id);

CREATE INDEX IF NOT EXISTS idx_advisory_requests_status
    ON advisory_requests (status);

CREATE INDEX IF NOT EXISTS idx_advisory_requests_created_at
    ON advisory_requests (created_at);

CREATE INDEX IF NOT EXISTS idx_advisory_requests_crop_name
    ON advisory_requests (crop_name);

-- ============================================================================
-- TABLE: community_posts
-- ============================================================================
-- Community forum posts created by farmers.
-- ============================================================================

CREATE TABLE IF NOT EXISTS community_posts (
    id           SERIAL PRIMARY KEY,
    author_name  VARCHAR(120)   NOT NULL,
    author_village VARCHAR(120) NOT NULL,
    title        VARCHAR(240)   NOT NULL,
    content      TEXT           NOT NULL,
    crop_tag     VARCHAR(120),
    likes        INTEGER        NOT NULL DEFAULT 0,
    pinned       BOOLEAN        NOT NULL DEFAULT FALSE,
    created_at   TIMESTAMP      NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- likes must not be negative
    CONSTRAINT chk_community_posts_likes
        CHECK (likes >= 0)
);

-- Indexes for community_posts
CREATE INDEX IF NOT EXISTS idx_community_posts_crop_tag
    ON community_posts (crop_tag);

CREATE INDEX IF NOT EXISTS idx_community_posts_created_at
    ON community_posts (created_at DESC);

CREATE INDEX IF NOT EXISTS idx_community_posts_pinned
    ON community_posts (pinned);

-- ============================================================================
-- TABLE: post_likes
-- ============================================================================
-- Many-to-many tracking of which users liked which posts.
-- A user can like a post only once; duplicate likes toggle off.
-- ============================================================================

CREATE TABLE IF NOT EXISTS post_likes (
    id         SERIAL PRIMARY KEY,
    post_id    INTEGER       NOT NULL,
    user_id    VARCHAR(120)  NOT NULL,  -- In production, use farmer_id FK
    created_at TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,

    -- Foreign key to community_posts
    CONSTRAINT fk_post_likes_post_id
        FOREIGN KEY (post_id) REFERENCES community_posts(id)
        ON DELETE CASCADE ON UPDATE CASCADE,

    -- One like per user per post
    CONSTRAINT uq_post_likes_post_user UNIQUE (post_id, user_id)
);

-- Index for checking if a user already liked a post
CREATE INDEX IF NOT EXISTS idx_post_likes_post_id_user_id
    ON post_likes (post_id, user_id);

-- ============================================================================
-- TRIGGERS: Auto-update updated_at timestamps
-- ============================================================================

-- Function to update updated_at column
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Apply trigger to crops table
DROP TRIGGER IF EXISTS trg_crops_updated_at ON crops;
CREATE TRIGGER trg_crops_updated_at
    BEFORE UPDATE ON crops
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to market_prices table
DROP TRIGGER IF EXISTS trg_market_prices_updated_at ON market_prices;
CREATE TRIGGER trg_market_prices_updated_at
    BEFORE UPDATE ON market_prices
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to farmers table
DROP TRIGGER IF EXISTS trg_farmers_updated_at ON farmers;
CREATE TRIGGER trg_farmers_updated_at
    BEFORE UPDATE ON farmers
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Apply trigger to advisory_requests table
DROP TRIGGER IF EXISTS trg_advisory_requests_updated_at ON advisory_requests;
CREATE TRIGGER trg_advisory_requests_updated_at
    BEFORE UPDATE ON advisory_requests
    FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- ============================================================================
-- VIEW: crop_market_summary
-- ============================================================================
-- Convenience view joining crops with their latest market prices.
-- ============================================================================

CREATE OR REPLACE VIEW crop_market_summary AS
SELECT
    c.id                AS crop_id,
    c.name              AS crop_name,
    c.category,
    c.season,
    c.avg_yield_quintal_per_acre,
    c.avg_market_price_per_quintal,
    c.min_water_requirement_mm,
    c.min_temperature_c,
    c.max_temperature_c,
    mp.mandi_name,
    mp.state,
    mp.district,
    mp.modal_price_per_quintal,
    mp.arrival_date,
    mp.commodity_grade
FROM crops c
LEFT JOIN market_prices mp ON c.name = mp.crop_name;

-- ============================================================================
-- SAMPLE DATA: crops
-- ============================================================================

INSERT INTO crops (name, category, season, avg_yield_quintal_per_acre, avg_market_price_per_quintal, min_water_requirement_mm, min_temperature_c, max_temperature_c, description)
VALUES
    ('Wheat',     'Cereal',    'Rabi',   20,  2125, 450,  3,  25, 'Staple cereal for cool dry climates. High domestic and export demand.'),
    ('Rice',      'Cereal',    'Kharif', 25,  1950, 1200, 20, 35, 'Primary food crop for half the world. Requires flooded fields and warm temperatures.'),
    ('Maize',     'Cereal',    'Kharif', 30,  1850, 500, 18, 32, 'Versatile crop for food, feed, and industry. Moderately drought-tolerant.'),
    ('Cotton',    'Cash Crop', 'Kharif', 15,  6000, 700, 21, 32, 'Major fiber crop supplying textile industry. High economic value per acre.'),
    ('Sugarcane', 'Cash Crop', 'Annual', 300,  315, 1500, 20, 35, 'Long-duration crop for sugar, jaggery, and ethanol. High water demand.'),
    ('Soybean',   'Pulse',     'Kharif', 12,  4300, 450, 20, 30, 'Protein-rich legume. Excellent soil nitrogen fixer for crop rotation.'),
    ('Mustard',   'Oilseed',   'Rabi',   10,  5050, 250, 10, 25, 'Drought-tolerant oilseed with high edible oil demand.'),
    ('Potato',    'Vegetable', 'Rabi',  120,  1200, 500, 15, 20, 'High-yield short-cycle cash crop. Strong local and export markets.'),
    ('Onion',     'Vegetable', 'Rabi',  200,  1800, 350, 13, 22, 'Essential vegetable with significant price volatility. High commercial value.'),
    ('Chickpea',  'Pulse',     'Rabi',   12,  5400, 300, 10, 25, 'Drought-tolerant pulse. Improves soil health with nitrogen fixation.')
ON CONFLICT (LOWER(name)) DO NOTHING;

-- ============================================================================
-- SAMPLE DATA: market_prices
-- ============================================================================

INSERT INTO market_prices (crop_name, mandi_name, state, district, min_price_per_quintal, modal_price_per_quintal, max_price_per_quintal, price_unit, arrival_date, commodity_grade)
VALUES
    ('Wheat',     'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior',   2025, 2125, 2250, 'Rs/quintal',      '2026-01-15', 'FAQ'),
    ('Soybean',   'Indore Mandi',  'Madhya Pradesh', 'Indore',    4100, 4300, 4550, 'Rs/quintal',      '2026-01-14', 'FAQ'),
    ('Mustard',   'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior',   4850, 5050, 5200, 'Rs/quintal',      '2026-01-15', 'FAQ'),
    ('Cotton',    'Khandwa Mandi', 'Madhya Pradesh', 'Khandwa',   5800, 6000, 6250, 'Rs/quintal',      '2026-01-13', 'Medium Staple'),
    ('Rice',      'Bhopal Mandi',  'Madhya Pradesh', 'Bhopal',    1820, 1950, 2100, 'Rs/quintal',      '2026-01-15', 'FAQ'),
    ('Chickpea',  'Indore Mandi',  'Madhya Pradesh', 'Indore',    5200, 5400, 5600, 'Rs/quintal',      '2026-01-14', 'FAQ'),
    ('Maize',     'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior',   1700, 1850, 1950, 'Rs/quintal',      '2026-01-15', 'FAQ'),
    ('Potato',    'Agra Mandi',    'Uttar Pradesh',  'Agra',      1100, 1200, 1400, 'Rs/quintal',      '2026-01-15', 'FAQ'),
    ('Onion',     'Nashik Mandi',  'Maharashtra',    'Nashik',    1600, 1800, 2100, 'Rs/quintal',      '2026-01-13', 'Medium'),
    ('Sugarcane', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior',    290,  315,  340, 'Rs/quintal',      '2026-01-15', 'FAQ')
ON CONFLICT DO NOTHING;

-- ============================================================================
-- SAMPLE DATA: community_posts
-- ============================================================================

INSERT INTO community_posts (author_name, author_village, title, content, crop_tag, likes, pinned, created_at)
VALUES
    ('Ramesh Kumar',  'Gwalior', 'Wheat yield tips for Rabi season',
     'I increased my wheat yield by 20% last season by applying zinc sulphate at the crown root initiation stage. Highly recommend!',
     'Wheat', 24, TRUE,  '2026-01-10'),
    ('Sunita Devi',   'Indore', 'Soybean pest management — natural approach',
     'Used neem oil spray every 15 days. Great results against aphids without chemical pesticides.',
     'Soybean', 18, TRUE, '2026-01-08'),
    ('Mohan Lal',     'Bhopal', 'Best mandi for chickpea in MP',
     'Indore mandi gives 3-5% better rates for chickpea compared to Bhopal. Transport cost is worth it.',
     'Chickpea', 31, FALSE, '2026-01-12'),
    ('Kavita Sharma', 'Gwalior', 'Mustard drip irrigation results',
     'Tried drip for 1 acre of mustard. Water usage down 40%, yield up 15%. ROI in 1 season.',
     'Mustard', 42, TRUE, '2026-01-05'),
    ('Arjun Singh',   'Khandwa', 'Cotton picking labor shortage solution',
     'Coordinated with 5 neighboring farms for shared labor during picking season. Reduced costs by 25%.',
     'Cotton', 15, FALSE, '2026-01-14'),
    ('Priya Patel',   'Nashik', 'Onion storage tips for better prices',
     'Proper curing before storage doubled my storage life. Got double the price in March vs January.',
     'Onion', 27, FALSE, '2026-01-11'),
    ('Dinesh Yadav',  'Agra', 'Potato seed selection guide',
     'Always buy certified seeds from authorized dealers. Saved me from a devastating viral infection last year.',
     'Potato', 19, FALSE, '2026-01-09'),
    ('Geeta Bai',     'Gwalior', 'Sugarcane variety recommendation',
     'Co 86032 has given consistent yields of 350+ quintal/acre in our area. Disease resistant too.',
     'Sugarcane', 33, TRUE, '2026-01-07'),
    ('Vijay Singh',   'Indore', 'Kharif planning for 2026',
     'Based on weather forecasts, planning soybean this season. Shared my full field preparation plan.',
     'Soybean', 12, FALSE, '2026-01-15'),
    ('Meera Kushwah', 'Bhopal', 'Rice nursery management tips',
     'Key is to maintain proper water level (2-3cm) and use recommended seed rate of 20kg/acre.',
     'Rice', 21, FALSE, '2026-01-13')
ON CONFLICT DO NOTHING;

-- ============================================================================
-- VERIFICATION QUERIES
-- ============================================================================

-- Verify row counts
SELECT 'crops' AS table_name, COUNT(*) AS row_count FROM crops
UNION ALL
SELECT 'market_prices', COUNT(*) FROM market_prices
UNION ALL
SELECT 'farmers', COUNT(*) FROM farmers
UNION ALL
SELECT 'advisory_requests', COUNT(*) FROM advisory_requests
UNION ALL
SELECT 'community_posts', COUNT(*) FROM community_posts
UNION ALL
SELECT 'post_likes', COUNT(*) FROM post_likes;

-- Verify indexes exist
SELECT indexname, indexdef
FROM pg_indexes
WHERE tablename IN ('crops', 'market_prices', 'farmers', 'advisory_requests', 'community_posts', 'post_likes')
ORDER BY tablename, indexname;
