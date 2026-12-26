import 'package:serverpod/serverpod.dart';

part 'crop.pb.dart';
part 'crop.pbserver.dart';

export 'crop.pb.dart';

class Crop extends SerializableEntity {
  int? id;
  String name;
  String category;
  String season;
  int avgYieldQuintalPerAcre;
  int avgMarketPricePerQuintal;
  int minWaterRequirementMm;
  int minTemperatureC;
  int maxTemperatureC;
  String description;

  Crop({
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

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setIntValue('id', id);
    serializationData.setStringValue('name', name);
    serializationData.setStringValue('category', category);
    serializationData.setStringValue('season', season);
    serializationData.setIntValue('avgYieldQuintalPerAcre', avgYieldQuintalPerAcre);
    serializationData.setIntValue('avgMarketPricePerQuintal', avgMarketPricePerQuintal);
    serializationData.setIntValue('minWaterRequirementMm', minWaterRequirementMm);
    serializationData.setIntValue('minTemperatureC', minTemperatureC);
    serializationData.setIntValue('maxTemperatureC', maxTemperatureC);
    serializationData.setStringValue('description', description);
  }

  @override
  Crop? deserialize(SerializationData serializationData, SerializationMode mode) {
    return Crop(
      id: serializationData.getIntValue('id'),
      name: serializationData.getStringValue('name'),
      category: serializationData.getStringValue('category'),
      season: serializationData.getStringValue('season'),
      avgYieldQuintalPerAcre: serializationData.getIntValue('avgYieldQuintalPerAcre'),
      avgMarketPricePerQuintal: serializationData.getIntValue('avgMarketPricePerQuintal'),
      minWaterRequirementMm: serializationData.getIntValue('minWaterRequirementMm'),
      minTemperatureC: serializationData.getIntValue('minTemperatureC'),
      maxTemperatureC: serializationData.getIntValue('maxTemperatureC'),
      description: serializationData.getStringValue('description'),
    );
  }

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
