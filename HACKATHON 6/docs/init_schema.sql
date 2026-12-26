CREATE TABLE IF NOT EXISTS crops (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) UNIQUE NOT NULL,
    category VARCHAR(50) NOT NULL,
    season VARCHAR(20) NOT NULL,
    avg_yield_quintal_per_acre DECIMAL(10,2),
    avg_market_price_per_quintal DECIMAL(10,2),
    min_water_requirement_mm DECIMAL(10,2),
    optimal_temp_min DECIMAL(5,2),
    optimal_temp_max DECIMAL(5,2),
    ph_min DECIMAL(4,2),
    ph_max DECIMAL(4,2),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS market_prices (
    id SERIAL PRIMARY KEY,
    crop_name VARCHAR(100) NOT NULL,
    mandi_name VARCHAR(200) NOT NULL,
    state VARCHAR(100) NOT NULL,
    district VARCHAR(100) NOT NULL,
    arrival_date DATE NOT NULL,
    min_price_per_quintal DECIMAL(10,2),
    max_price_per_quintal DECIMAL(10,2),
    modal_price_per_quintal DECIMAL(10,2),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS community_posts (
    id SERIAL PRIMARY KEY,
    author_name VARCHAR(100) NOT NULL,
    author_village VARCHAR(200) NOT NULL,
    title VARCHAR(500) NOT NULL,
    content TEXT NOT NULL,
    crop_tag VARCHAR(100),
    likes INTEGER DEFAULT 0,
    pinned BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS weather_data (
    id SERIAL PRIMARY KEY,
    location VARCHAR(200) NOT NULL,
    temperature_min DECIMAL(5,2),
    temperature_max DECIMAL(5,2),
    rainfall_mm DECIMAL(10,2),
    humidity_percent DECIMAL(5,2),
    recorded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_crops_name ON crops(name);
CREATE INDEX IF NOT EXISTS idx_crops_season ON crops(season);
CREATE INDEX IF NOT EXISTS idx_market_prices_crop ON market_prices(crop_name);
CREATE INDEX IF NOT EXISTS idx_market_prices_state ON market_prices(state);
CREATE INDEX IF NOT EXISTS idx_community_posts_crop_tag ON community_posts(crop_tag);

INSERT INTO crops (name, category, season, avg_yield_quintal_per_acre, avg_market_price_per_quintal, min_water_requirement_mm, optimal_temp_min, optimal_temp_max, ph_min, ph_max, description) VALUES
('Wheat', 'Cereal', 'Rabi', 20.0, 2125.0, 450.0, 15.0, 25.0, 6.0, 7.5, 'A widely grown cereal crop suitable for cool, dry climates'),
('Rice', 'Cereal', 'Kharif', 25.0, 1850.0, 1200.0, 20.0, 35.0, 5.5, 7.0, 'Requires abundant water and warm temperatures'),
('Soybean', 'Pulse', 'Kharif', 12.0, 4200.0, 450.0, 25.0, 35.0, 6.0, 7.5, 'High-protein legume, excellent for soil fertility'),
('Chickpea', 'Pulse', 'Rabi', 8.0, 4800.0, 300.0, 20.0, 30.0, 6.0, 8.0, 'Drought-tolerant pulse crop'),
('Mustard', 'Oilseed', 'Rabi', 10.0, 5100.0, 350.0, 15.0, 25.0, 6.0, 7.5, 'Popular oilseed for Rabi season'),
('Cotton', 'Cash Crop', 'Kharif', 15.0, 6200.0, 700.0, 25.0, 40.0, 5.8, 8.0, 'Major cash crop requiring long frost-free period'),
('Maize', 'Cereal', 'Kharif', 22.0, 1850.0, 500.0, 20.0, 30.0, 5.5, 7.0, 'Versatile cereal crop'),
('Sugarcane', 'Cash Crop', 'Annual', 350.0, 3500.0, 1500.0, 20.0, 40.0, 6.0, 7.5, 'Perennial grass requiring warm climate'),
('Potato', 'Vegetable', 'Rabi', 150.0, 1200.0, 500.0, 15.0, 25.0, 5.0, 6.5, 'Cool-season tuber crop'),
('Onion', 'Vegetable', 'Rabi', 180.0, 2200.0, 350.0, 15.0, 30.0, 6.0, 7.0, 'Cool-season bulb crop')
ON CONFLICT (name) DO NOTHING;

INSERT INTO market_prices (crop_name, mandi_name, state, district, arrival_date, min_price_per_quintal, max_price_per_quintal, modal_price_per_quintal) VALUES
('Wheat', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 2100.0, 2150.0, 2125.0),
('Wheat', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 2110.0, 2165.0, 2135.0),
('Wheat', 'Bhopal Mandi', 'Madhya Pradesh', 'Bhopal', '2026-01-20', 2095.0, 2140.0, 2120.0),
('Rice', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 1800.0, 1920.0, 1850.0),
('Rice', 'Bhopal Mandi', 'Madhya Pradesh', 'Bhopal', '2026-01-20', 1750.0, 1900.0, 1820.0),
('Soybean', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 4150.0, 4300.0, 4200.0),
('Soybean', 'Khandwa Mandi', 'Madhya Pradesh', 'Khandwa', '2026-01-20', 4100.0, 4250.0, 4150.0),
('Chickpea', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 4750.0, 4900.0, 4800.0),
('Chickpea', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 4700.0, 4850.0, 4780.0),
('Mustard', 'Bhopal Mandi', 'Madhya Pradesh', 'Bhopal', '2026-01-20', 5000.0, 5250.0, 5100.0),
('Mustard', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 5050.0, 5200.0, 5120.0),
('Cotton', 'Khandwa Mandi', 'Madhya Pradesh', 'Khandwa', '2026-01-20', 6100.0, 6350.0, 6200.0),
('Cotton', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 6150.0, 6300.0, 6220.0),
('Maize', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 1800.0, 1900.0, 1850.0),
('Maize', 'Bhopal Mandi', 'Madhya Pradesh', 'Bhopal', '2026-01-20', 1750.0, 1880.0, 1820.0),
('Sugarcane', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 3400.0, 3600.0, 3500.0),
('Sugarcane', 'Indore Mandi', 'Madhya Pradesh', 'Indore', '2026-01-20', 3450.0, 3550.0, 3520.0),
('Potato', 'Agra Mandi', 'Uttar Pradesh', 'Agra', '2026-01-20', 1150.0, 1250.0, 1200.0),
('Potato', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 1180.0, 1240.0, 1220.0),
('Onion', 'Nashik Mandi', 'Maharashtra', 'Nashik', '2026-01-20', 2100.0, 2350.0, 2200.0),
('Onion', 'Gwalior Mandi', 'Madhya Pradesh', 'Gwalior', '2026-01-20', 2000.0, 2300.0, 2150.0)
ON CONFLICT DO NOTHING;

INSERT INTO community_posts (author_name, author_village, title, content, crop_tag, likes, pinned, created_at) VALUES
('Ramesh Kumar', 'Gwalior', 'Wheat yield tips for Rabi season', 'I increased my wheat yield by 20% last season by applying zinc sulphate at the crown root initiation stage.', 'Wheat', 24, true, '2026-01-10'),
('Sunita Devi', 'Indore', 'Soybean pest management - natural approach', 'Used neem oil spray every 15 days. Great results against aphids without chemical pesticides.', 'Soybean', 18, true, '2026-01-08'),
('Mohan Lal', 'Bhopal', 'Best mandi for chickpea in MP', 'Indore mandi gives 3-5% better rates for chickpea compared to Bhopal.', 'Chickpea', 31, false, '2026-01-12'),
('Kavita Sharma', 'Gwalior', 'Mustard drip irrigation results', 'Tried drip for 1 acre of mustard. Water usage down 40%, yield up 15%.', 'Mustard', 42, true, '2026-01-05')
ON CONFLICT DO NOTHING;

INSERT INTO weather_data (location, temperature_min, temperature_max, rainfall_mm, humidity_percent) VALUES
('Gwalior, MP', 8.0, 22.0, 0.0, 45.0),
('Indore, MP', 10.0, 24.0, 0.0, 42.0),
('Bhopal, MP', 9.0, 23.0, 0.0, 44.0),
('Nashik, MH', 12.0, 26.0, 0.0, 40.0),
('Khandwa, MP', 11.0, 25.0, 0.0, 43.0);
