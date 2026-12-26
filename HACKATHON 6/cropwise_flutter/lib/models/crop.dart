class Crop {
  final int? id;
  final String name;
  final String category;
  final String season;
  final int avgYieldQuintalPerAcre;
  final int avgMarketPricePerQuintal;
  final int minWaterRequirementMm;
  final int minTemperatureC;
  final int maxTemperatureC;
  final String description;

  const Crop({
    this.id,
    required this.name,
    required this.category,
    required this.season,
    required this.avgYieldQuintalPerAcre,
    required this.avgMarketPricePerQuintal,
    required this.minWaterRequirementMm,
    required this.minTemperatureC,
    required this.maxTemperatureC,
    required this.description,
  });

  factory Crop.fromJson(Map<String, dynamic> json) => Crop(
    id: json['id'] as int?,
    name: json['name'] as String,
    category: json['category'] as String,
    season: json['season'] as String,
    avgYieldQuintalPerAcre: json['avgYieldQuintalPerAcre'] as int,
    avgMarketPricePerQuintal: json['avgMarketPricePerQuintal'] as int,
    minWaterRequirementMm: json['minWaterRequirementMm'] as int,
    minTemperatureC: json['minTemperatureC'] as int,
    maxTemperatureC: json['maxTemperatureC'] as int,
    description: json['description'] as String,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'name': name,
    'category': category,
    'season': season,
    'avgYieldQuintalPerAcre': avgYieldQuintalPerAcre,
    'avgMarketPricePerQuintal': avgMarketPricePerQuintal,
    'minWaterRequirementMm': minWaterRequirementMm,
    'minTemperatureC': minTemperatureC,
    'maxTemperatureC': maxTemperatureC,
    'description': description,
  };
}
