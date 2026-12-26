import 'package:serverpod/serverpod.dart';

/// Migration 001: Create initial tables for RouteMate
class V001InitialMigration extends Migration {
  @override
  int get version => 1;

  @override
  Future<void> up(DatabaseManager database) async {
    await database.connection.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id SERIAL PRIMARY KEY,
        email VARCHAR(255) UNIQUE NOT NULL,
        name VARCHAR(255) NOT NULL,
        phone VARCHAR(20),
        home_lat DOUBLE PRECISION,
        home_lng DOUBLE PRECISION,
        work_lat DOUBLE PRECISION,
        work_lng DOUBLE PRECISION,
        profile_image_url TEXT,
        created_at TIMESTAMP NOT NULL DEFAULT NOW(),
        is_active BOOLEAN DEFAULT TRUE
      );
    ''');

    await database.connection.execute('''
      CREATE TABLE IF NOT EXISTS commute_routes (
        id SERIAL PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users(id),
        name VARCHAR(255) NOT NULL,
        start_lat DOUBLE PRECISION NOT NULL,
        start_lng DOUBLE PRECISION NOT NULL,
        end_lat DOUBLE PRECISION NOT NULL,
        end_lng DOUBLE PRECISION NOT NULL,
        start_address TEXT NOT NULL,
        end_address TEXT NOT NULL,
        departure_time JSON NOT NULL,
        return_time JSON NOT NULL,
        days_of_week INTEGER[] NOT NULL,
        created_at TIMESTAMP DEFAULT NOW(),
        is_active BOOLEAN DEFAULT TRUE
      );
    ''');

    await database.connection.execute('''
      CREATE INDEX IF NOT EXISTS idx_commute_routes_user_id ON commute_routes(user_id);
    ''');

    await database.connection.execute('''
      CREATE TABLE IF NOT EXISTS ride_requests (
        id SERIAL PRIMARY KEY,
        requester_id INTEGER NOT NULL REFERENCES users(id),
        route_id INTEGER NOT NULL REFERENCES commute_routes(id),
        partner_id INTEGER NOT NULL REFERENCES users(id),
        status VARCHAR(20) DEFAULT 'pending',
        request_date TIMESTAMP NOT NULL DEFAULT NOW(),
        accepted_date TIMESTAMP,
        completed_date TIMESTAMP,
        notes TEXT,
        actual_distance DOUBLE PRECISION,
        carbon_saved DOUBLE PRECISION,
        created_at TIMESTAMP DEFAULT NOW()
      );
    ''');

    await database.connection.execute('''
      CREATE INDEX IF NOT EXISTS idx_ride_requests_requester ON ride_requests(requester_id);
    ''');

    await database.connection.execute('''
      CREATE INDEX IF NOT EXISTS idx_ride_requests_partner ON ride_requests(partner_id);
    ''');
  }

  @override
  Future<void> down(DatabaseManager database) async {
    await database.connection.execute('DROP TABLE IF EXISTS ride_requests CASCADE;');
    await database.connection.execute('DROP TABLE IF EXISTS commute_routes CASCADE;');
    await database.connection.execute('DROP TABLE IF EXISTS users CASCADE;');
  }
}
