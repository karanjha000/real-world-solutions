import 'dart:async';
import 'package:serverpod/serverpod.dart';

/// Initial schema migration: creates the foundational CropWise tables.
///
/// This migration is intended to run once during database setup.  Each
/// `CREATE TABLE` statement is wrapped in a `try/catch` so that re-running
/// the migration on an existing schema does not raise an error.
Future<void> run001InitSchema(DatabasePoolManager poolManager) async {
  final conn = await poolManager.getConnection();

  try {
    // ---------------------------------------------------------------- //
    //  Crops table                                                       //
    // ---------------------------------------------------------------- //
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS crops (
        id               SERIAL PRIMARY KEY,
        name              VARCHAR(120) NOT NULL,
        category          VARCHAR(60)  NOT NULL,
        season            VARCHAR(30)  NOT NULL,
        avg_yield_quintal_per_acre  INTEGER NOT NULL DEFAULT 0,
        avg_market_price_per_quintal INTEGER NOT NULL DEFAULT 0,
        min_water_requirement_mm     INTEGER NOT NULL DEFAULT 0,
        min_temperature_c            INTEGER NOT NULL DEFAULT 0,
        max_temperature_c            INTEGER NOT NULL DEFAULT 0,
        description       TEXT,
        created_at        TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at        TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    // Index for season-filter queries
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_crops_season
        ON crops (season);
    ''');

    // Index for category-based queries
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_crops_category
        ON crops (category);
    ''');

    // Full-text search index (GIN) on name + description
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_crops_search
        ON crops USING GIN (to_tsvector('english', name || ' ' || COALESCE(description, '')));
    ''');

    // ---------------------------------------------------------------- //
    //  Market prices table                                               //
    // ---------------------------------------------------------------- //
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS market_prices (
        id               SERIAL PRIMARY KEY,
        crop_name         VARCHAR(120) NOT NULL,
        mandi_name        VARCHAR(120) NOT NULL,
        state             VARCHAR(60)  NOT NULL,
        district          VARCHAR(60)  NOT NULL,
        min_price_per_quintal   INTEGER NOT NULL DEFAULT 0,
        modal_price_per_quintal INTEGER NOT NULL DEFAULT 0,
        max_price_per_quintal   INTEGER NOT NULL DEFAULT 0,
        price_unit        VARCHAR(30)  NOT NULL DEFAULT 'Rs/quintal',
        arrival_date      DATE         NOT NULL,
        commodity_grade   VARCHAR(60),
        created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    // Index for crop-name lookups
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_market_prices_crop_name
        ON market_prices (crop_name);
    ''');

    // Composite index for state + district queries
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_market_prices_state_district
        ON market_prices (state, district);
    ''');

    // Index for arrival date sorting
    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_market_prices_arrival_date
        ON market_prices (arrival_date);
    ''');

    // ---------------------------------------------------------------- //
    //  Farmers table                                                     //
    // ---------------------------------------------------------------- //
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS farmers (
        id               SERIAL PRIMARY KEY,
        full_name         VARCHAR(120) NOT NULL,
        phone_number      VARCHAR(20)  NOT NULL UNIQUE,
        email             VARCHAR(180),
        state             VARCHAR(60)  NOT NULL,
        district          VARCHAR(60)  NOT NULL,
        preferred_crops   TEXT,
        soil_type         VARCHAR(60),
        created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_farmers_phone
        ON farmers (phone_number);
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_farmers_state_district
        ON farmers (state, district);
    ''');

    // ---------------------------------------------------------------- //
    //  Advisory requests table                                           //
    // ---------------------------------------------------------------- //
    await conn.execute('''
      CREATE TABLE IF NOT EXISTS advisory_requests (
        id               SERIAL PRIMARY KEY,
        farmer_id         INTEGER     NOT NULL REFERENCES farmers(id) ON DELETE CASCADE,
        crop_name         VARCHAR(120) NOT NULL,
        season            VARCHAR(30)  NOT NULL,
        question          TEXT         NOT NULL,
        status            VARCHAR(20)  NOT NULL DEFAULT 'pending',
        response          TEXT,
        created_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
        updated_at        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP
      );
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_advisory_requests_farmer_id
        ON advisory_requests (farmer_id);
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_advisory_requests_status
        ON advisory_requests (status);
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_advisory_requests_created_at
        ON advisory_requests (created_at);
    ''');

    await conn.execute('''
      CREATE INDEX IF NOT EXISTS idx_advisory_requests_crop_name
        ON advisory_requests (crop_name);
    ''');

    Logging().info('Migration 001_init_schema completed successfully.');
  } on Exception catch (e, st) {
    Logging().error('Migration 001_init_schema failed',
        error: e, stackTrace: st);
    rethrow;
  } finally {
    await poolManager.releaseConnection(conn);
  }
}
