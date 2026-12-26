import 'package:serverpod/serverpod.dart';
import 'crop.dart';
import 'market_price.dart';

part 'crop_endpoints.pb.dart';
part 'crop_endpoints.pbserver.dart';

/// CropEndpoints — Serverpod endpoint exposing CropWise agricultural data APIs.
///
/// ## Endpoints exposed
/// | Method | Description |
/// |--------|-------------|
/// | `listCrops` | List all crops, optionally filtered by season |
/// | `getCrop`   | Retrieve a single crop by name (case-insensitive) |
/// | `recommendCrops` | Recommend crops matching climate/water/season constraints |
/// | `searchCrops` | Full-text search across crop name, category, and description |
/// | `getMarketPrices` | List market prices, optionally filtered by crop/state/district |
/// | `compareCropPrices` | Compare prices across mandis for a given crop |
/// | `getAvailableCrops` | Return sorted unique crop names available in the market |
class CropEndpoints extends Endpoint {
  // --- Reference dataset (replace with PostgreSQL queries in production) ---

  final List<Crop> _crops = [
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

  final List<MarketPrice> _marketPrices = [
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

  // ------------------------------------------------------------------ //
  //  Crop endpoints                                                     //
  // ------------------------------------------------------------------ //

  /// Returns the full list of crops, optionally filtered by season.
  ///
  /// **Parameters:**
  /// - `seasonFilter` — optional season name (e.g. "Rabi", "Kharif", "Annual").
  ///   Comparison is case-insensitive.
  ///
  /// **Returns:** A list of matching [Crop] objects.  Returns all crops if
  /// `seasonFilter` is null or empty.
  Future<List<Crop>> listCrops(Session session, {String? seasonFilter}) async {
    if (seasonFilter == null || seasonFilter.isEmpty) return _crops;
    final normalized = seasonFilter.trim().toLowerCase();
    return _crops
        .where((c) => c.season.toLowerCase() == normalized)
        .toList();
  }

  /// Retrieves a single crop by its name.
  ///
  /// **Parameters:**
  /// - `name` — the crop name to look up (case-insensitive).
  ///
  /// **Returns:** The matching [Crop], or `null` if no crop matches.
  Future<Crop?> getCrop(Session session, String name) async {
    if (name.trim().isEmpty) return null;
    final normalized = name.trim().toLowerCase();
    try {
      return _crops.firstWhere(
        (c) => c.name.toLowerCase() == normalized,
      );
    } on StateError {
      return null;
    }
  }

  /// Recommends crops that match the given environmental constraints.
  ///
  /// A crop is recommended when:
  /// - Its season matches the requested season, OR it is an "Annual" crop.
  /// - Its `minWaterRequirementMm` is less than or equal to `availableWaterMm`.
  /// - `avgMinTempC` is at or above the crop's `minTemperatureC`.
  /// - `avgMaxTempC` is at or below the crop's `maxTemperatureC`.
  ///
  /// **Parameters:**
  /// - `season` — target season ("Rabi", "Kharif", "Annual").
  /// - `availableWaterMm` — available irrigation water in mm.
  /// - `avgMinTempC` — expected minimum temperature in Celsius.
  /// - `avgMaxTempC` — expected maximum temperature in Celsius.
  ///
  /// **Returns:** A (possibly empty) list of recommended [Crop] objects.
  Future<List<Crop>> recommendCrops(
    Session session, {
    required String season,
    required int availableWaterMm,
    required int avgMinTempC,
    required int avgMaxTempC,
  }) async {
    final normalizedSeason = season.trim().toLowerCase();
    return _crops.where((c) {
      final seasonOk = c.season.toLowerCase() == normalizedSeason ||
          c.season.toLowerCase() == 'annual';
      final waterOk = c.minWaterRequirementMm <= availableWaterMm;
      final tempOk = avgMinTempC >= c.minTemperatureC &&
          avgMaxTempC <= c.maxTemperatureC;
      return seasonOk && waterOk && tempOk;
    }).toList();
  }

  /// Performs a full-text search across crop names, categories, and descriptions.
  ///
  /// **Parameters:**
  /// - `query` — the search term.  Matching is case-insensitive.
  ///
  /// **Returns:** All crops whose name, category, or description contains the
  /// query string.  Returns an empty list if `query` is empty.
  Future<List<Crop>> searchCrops(Session session, String query) async {
    if (query.trim().isEmpty) return [];
    final q = query.trim().toLowerCase();
    return _crops.where((c) {
      return c.name.toLowerCase().contains(q) ||
          c.category.toLowerCase().contains(q) ||
          c.description.toLowerCase().contains(q);
    }).toList();
  }

  // ------------------------------------------------------------------ //
  //  Market price endpoints                                             //
  // ------------------------------------------------------------------ //

  /// Returns market prices, optionally filtered by crop, state, and/or district.
  ///
  /// **Parameters:**
  /// - `cropName` — optional crop name filter (case-insensitive).
  /// - `state` — optional state name filter (case-insensitive).
  /// - `district` — optional district name filter (case-insensitive).
  ///
  /// **Returns:** A list of matching [MarketPrice] records.  Returns all
  /// records when no filters are provided.
  Future<List<MarketPrice>> getMarketPrices(
    Session session, {
    String? cropName,
    String? state,
    String? district,
  }) async {
    var results = _marketPrices;
    if (cropName != null && cropName.trim().isNotEmpty) {
      final normalized = cropName.trim().toLowerCase();
      results = results.where((p) => p.cropName.toLowerCase() == normalized).toList();
    }
    if (state != null && state.trim().isNotEmpty) {
      final normalized = state.trim().toLowerCase();
      results = results.where((p) => p.state.toLowerCase() == normalized).toList();
    }
    if (district != null && district.trim().isNotEmpty) {
      final normalized = district.trim().toLowerCase();
      results = results.where((p) => p.district.toLowerCase() == normalized).toList();
    }
    return results;
  }

  /// Compares market prices for a specific crop across all mandis.
  ///
  /// **Parameters:**
  /// - `cropName` — the crop to compare (case-insensitive).
  ///
  /// **Returns:** A list of [MarketPrice] records matching the crop name.
  /// Returns an empty list if the crop is not found in market data.
  Future<List<MarketPrice>> compareCropPrices(
      Session session, String cropName) async {
    if (cropName.trim().isEmpty) return [];
    final normalized = cropName.trim().toLowerCase();
    return _marketPrices
        .where((p) => p.cropName.toLowerCase() == normalized)
        .toList();
  }

  /// Returns a sorted list of unique crop names present in market data.
  ///
  /// **Returns:** Alphabetically sorted list of crop name strings.
  Future<List<String>> getAvailableCrops(Session session) async {
    final unique = _marketPrices
        .map((p) => p.cropName)
        .toSet()
        .toList();
    unique.sort();
    return unique;
  }
}
