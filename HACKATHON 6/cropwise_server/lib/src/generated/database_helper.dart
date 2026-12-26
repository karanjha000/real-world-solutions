import 'dart:async';
import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import 'package:cropwise_server/src/generated/crop.dart';
import 'package:cropwise_server/src/generated/market_price.dart';
import 'package:cropwise_server/src/generated/migrations/001_init_schema.dart';

/// Helper that initializes the PostgreSQL connection, runs migrations, and
/// seeds the reference dataset so that the server is ready to serve requests.
class DatabaseHelper {
  static const int _referenceCropCount = 10;
  static const int _referenceMarketPriceCount = 10;

  final DatabasePoolManager _poolManager;

  DatabaseHelper(this._poolManager);

  // ------------------------------------------------------------------ //
  //  Connection management                                              //
  // ------------------------------------------------------------------ //

  /// Returns the underlying [DatabasePoolManager] for use by endpoints
  /// that need direct SQL access.
  DatabasePoolManager get poolManager => _poolManager;

  /// Acquires a dedicated database connection from the pool.
  Future<DatabaseConnection> acquireConnection() async {
    return _poolManager.getConnection();
  }

  /// Releases a connection back to the pool.
  Future<void> releaseConnection(DatabaseConnection conn) async {
    await _poolManager.releaseConnection(conn);
  }

  // ------------------------------------------------------------------ //
  //  Migrations                                                         //
  // ------------------------------------------------------------------ //

  /// Runs all pending migrations in order.  In a production deployment
  /// this would inspect a `schema_migrations` table to avoid re-running
  /// completed migrations; the simplified version below always executes
  /// the initial schema.
  Future<void> runMigrations() async {
    Logging().info('Running database migrations...');
    await run001InitSchema(_poolManager);
    Logging().info('All migrations completed.');
  }

  // ------------------------------------------------------------------ //
  //  Seeding                                                             //
  // ------------------------------------------------------------------ //

  /// Inserts reference data into the database if the tables are empty.
  /// This makes the server immediately usable after first start.
  Future<void> seedInitialData() async {
    final conn = await _poolManager.getConnection();
    try {
      final cropRowCount = await _countRows(conn, 'crops');
      if (cropRowCount == 0) {
        Logging().info('Seeding reference crops...');
        await _seedCrops(conn);
        Logging().info('Seeding reference market prices...');
        await _seedMarketPrices(conn);
        Logging().info('Initial data seeding completed.');
      } else {
        Logging()
            .info('Crops table already has data ($cropRowCount rows); skipping seed.');
      }
    } on Exception catch (e, st) {
      Logging().error('Seeding initial data failed', error: e, stackTrace: st);
      rethrow;
    } finally {
      await _poolManager.releaseConnection(conn);
    }
  }

  // ------------------------------------------------------------------ //
  //  Full initialization                                                 //
  // ------------------------------------------------------------------ //

  /// Orchestrates the complete database setup:
  ///   1. Acquire pool / ensure connection is live
  ///   2. Run migrations
  ///   3. Seed reference data
  Future<void> initialize() async {
    await runMigrations();
    await seedInitialData();
  }

  // ------------------------------------------------------------------ //
  //  Private seed helpers                                                //
  // ------------------------------------------------------------------ //

  Future<void> _seedCrops(DatabaseConnection conn) async {
    final crops = _referenceCrops();
    for (final crop in crops) {
      await conn.execute('''
        INSERT INTO crops
          (name, category, season, avg_yield_quintal_per_acre,
           avg_market_price_per_quintal, min_water_requirement_mm,
           min_temperature_c, max_temperature_c, description)
        VALUES
          (@name, @category, @season, @avgYield,
           @avgPrice, @minWater, @minTemp, @maxTemp, @description);
      ''', namedParameters: {
        'name': crop.name,
        'category': crop.category,
        'season': crop.season,
        'avgYield': crop.avgYieldQuintalPerAcre,
        'avgPrice': crop.avgMarketPricePerQuintal,
        'minWater': crop.minWaterRequirementMm,
        'minTemp': crop.minTemperatureC,
        'maxTemp': crop.maxTemperatureC,
        'description': crop.description,
      });
    }
  }

  Future<void> _seedMarketPrices(DatabaseConnection conn) async {
    final prices = _referenceMarketPrices();
    for (final price in prices) {
      await conn.execute('''
        INSERT INTO market_prices
          (crop_name, mandi_name, state, district,
           min_price_per_quintal, modal_price_per_quintal, max_price_per_quintal,
           price_unit, arrival_date, commodity_grade)
        VALUES
          (@cropName, @mandiName, @state, @district,
           @minPrice, @modalPrice, @maxPrice,
           @priceUnit, @arrivalDate, @grade);
      ''', namedParameters: {
        'cropName': price.cropName,
        'mandiName': price.mandiName,
        'state': price.state,
        'district': price.district,
        'minPrice': price.minPricePerQuintal,
        'modalPrice': price.modalPricePerQuintal,
        'maxPrice': price.maxPricePerQuintal,
        'priceUnit': price.priceUnit,
        'arrivalDate': price.arrivalDate,
        'grade': price.commodityGrade,
      });
    }
  }

  Future<int> _countRows(DatabaseConnection conn, String table) async {
    final result = await conn.execute('SELECT COUNT(*) FROM $table;');
    return result.first[0] as int;
  }

  // ------------------------------------------------------------------ //
  //  Reference data (mirrors in-memory data in CropEndpoints)           //
  // ------------------------------------------------------------------ //

  List<Crop> _referenceCrops() => [
        Crop(
            name: 'Wheat',
            category: 'Cereal',
            season: 'Rabi',
            avgYieldQuintalPerAcre: 20,
            avgMarketPricePerQuintal: 2125,
            minWaterRequirementMm: 450,
            minTemperatureC: 3,
            maxTemperatureC: 25,
            description:
                'Staple cereal for cool dry climates. High domestic and export demand.'),
        Crop(
            name: 'Rice',
            category: 'Cereal',
            season: 'Kharif',
            avgYieldQuintalPerAcre: 25,
            avgMarketPricePerQuintal: 1950,
            minWaterRequirementMm: 1200,
            minTemperatureC: 20,
            maxTemperatureC: 35,
            description:
                'Primary food crop for half the world. Requires flooded fields and warm temperatures.'),
        Crop(
            name: 'Maize',
            category: 'Cereal',
            season: 'Kharif',
            avgYieldQuintalPerAcre: 30,
            avgMarketPricePerQuintal: 1850,
            minWaterRequirementMm: 500,
            minTemperatureC: 18,
            maxTemperatureC: 32,
            description:
                'Versatile crop for food, feed, and industry. Moderately drought-tolerant.'),
        Crop(
            name: 'Cotton',
            category: 'Cash Crop',
            season: 'Kharif',
            avgYieldQuintalPerAcre: 15,
            avgMarketPricePerQuintal: 6000,
            minWaterRequirementMm: 700,
            minTemperatureC: 21,
            maxTemperatureC: 32,
            description:
                'Major fiber crop supplying textile industry. High economic value per acre.'),
        Crop(
            name: 'Sugarcane',
            category: 'Cash Crop',
            season: 'Annual',
            avgYieldQuintalPerAcre: 300,
            avgMarketPricePerQuintal: 315,
            minWaterRequirementMm: 1500,
            minTemperatureC: 20,
            maxTemperatureC: 35,
            description:
                'Long-duration crop for sugar, jaggery, and ethanol. High water demand.'),
        Crop(
            name: 'Soybean',
            category: 'Pulse',
            season: 'Kharif',
            avgYieldQuintalPerAcre: 12,
            avgMarketPricePerQuintal: 4300,
            minWaterRequirementMm: 450,
            minTemperatureC: 20,
            maxTemperatureC: 30,
            description:
                'Protein-rich legume. Excellent soil nitrogen fixer for crop rotation.'),
        Crop(
            name: 'Mustard',
            category: 'Oilseed',
            season: 'Rabi',
            avgYieldQuintalPerAcre: 10,
            avgMarketPricePerQuintal: 5050,
            minWaterRequirementMm: 250,
            minTemperatureC: 10,
            maxTemperatureC: 25,
            description:
                'Drought-tolerant oilseed with high edible oil demand.'),
        Crop(
            name: 'Potato',
            category: 'Vegetable',
            season: 'Rabi',
            avgYieldQuintalPerAcre: 120,
            avgMarketPricePerQuintal: 1200,
            minWaterRequirementMm: 500,
            minTemperatureC: 15,
            maxTemperatureC: 20,
            description:
                'High-yield short-cycle cash crop. Strong local and export markets.'),
        Crop(
            name: 'Onion',
            category: 'Vegetable',
            season: 'Rabi',
            avgYieldQuintalPerAcre: 200,
            avgMarketPricePerQuintal: 1800,
            minWaterRequirementMm: 350,
            minTemperatureC: 13,
            maxTemperatureC: 22,
            description:
                'Essential vegetable with significant price volatility. High commercial value.'),
        Crop(
            name: 'Chickpea',
            category: 'Pulse',
            season: 'Rabi',
            avgYieldQuintalPerAcre: 12,
            avgMarketPricePerQuintal: 5400,
            minWaterRequirementMm: 300,
            minTemperatureC: 10,
            maxTemperatureC: 25,
            description:
                'Drought-tolerant pulse. Improves soil health with nitrogen fixation.'),
      ];

  List<MarketPrice> _referenceMarketPrices() => [
        MarketPrice(
            cropName: 'Wheat',
            mandiName: 'Gwalior Mandi',
            state: 'Madhya Pradesh',
            district: 'Gwalior',
            minPricePerQuintal: 2025,
            modalPricePerQuintal: 2125,
            maxPricePerQuintal: 2250,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Soybean',
            mandiName: 'Indore Mandi',
            state: 'Madhya Pradesh',
            district: 'Indore',
            minPricePerQuintal: 4100,
            modalPricePerQuintal: 4300,
            maxPricePerQuintal: 4550,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-14',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Mustard',
            mandiName: 'Gwalior Mandi',
            state: 'Madhya Pradesh',
            district: 'Gwalior',
            minPricePerQuintal: 4850,
            modalPricePerQuintal: 5050,
            maxPricePerQuintal: 5200,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Cotton',
            mandiName: 'Khandwa Mandi',
            state: 'Madhya Pradesh',
            district: 'Khandwa',
            minPricePerQuintal: 5800,
            modalPricePerQuintal: 6000,
            maxPricePerQuintal: 6250,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-13',
            commodityGrade: 'Medium Staple'),
        MarketPrice(
            cropName: 'Rice',
            mandiName: 'Bhopal Mandi',
            state: 'Madhya Pradesh',
            district: 'Bhopal',
            minPricePerQuintal: 1820,
            modalPricePerQuintal: 1950,
            maxPricePerQuintal: 2100,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Chickpea',
            mandiName: 'Indore Mandi',
            state: 'Madhya Pradesh',
            district: 'Indore',
            minPricePerQuintal: 5200,
            modalPricePerQuintal: 5400,
            maxPricePerQuintal: 5600,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-14',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Maize',
            mandiName: 'Gwalior Mandi',
            state: 'Madhya Pradesh',
            district: 'Gwalior',
            minPricePerQuintal: 1700,
            modalPricePerQuintal: 1850,
            maxPricePerQuintal: 1950,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Potato',
            mandiName: 'Agra Mandi',
            state: 'Uttar Pradesh',
            district: 'Agra',
            minPricePerQuintal: 1100,
            modalPricePerQuintal: 1200,
            maxPricePerQuintal: 1400,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
        MarketPrice(
            cropName: 'Onion',
            mandiName: 'Nashik Mandi',
            state: 'Maharashtra',
            district: 'Nashik',
            minPricePerQuintal: 1600,
            modalPricePerQuintal: 1800,
            maxPricePerQuintal: 2100,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-13',
            commodityGrade: 'Medium'),
        MarketPrice(
            cropName: 'Sugarcane',
            mandiName: 'Gwalior Mandi',
            state: 'Madhya Pradesh',
            district: 'Gwalior',
            minPricePerQuintal: 290,
            modalPricePerQuintal: 315,
            maxPricePerQuintal: 340,
            priceUnit: 'Rs/quintal',
            arrivalDate: '2026-01-15',
            commodityGrade: 'FAQ'),
      ];
}
