import 'package:serverpod/serverpod.dart';

part 'market_price.pb.dart';
part 'market_price.pbserver.dart';

export 'market_price.pb.dart';

class MarketPrice extends SerializableEntity {
  int? id;
  String cropName;
  String mandiName;
  String state;
  String district;
  int minPricePerQuintal;
  int modalPricePerQuintal;
  int maxPricePerQuintal;
  String priceUnit;
  String arrivalDate;
  String commodityGrade;

  MarketPrice({
    this.id,
    required this.cropName,
    required this.mandiName,
    required this.state,
    required this.district,
    required this.minPricePerQuintal,
    required this.modalPricePerQuintal,
    required this.maxPricePerQuintal,
    required this.priceUnit,
    required this.arrivalDate,
    required this.commodityGrade,
  });

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setIntValue('id', id);
    serializationData.setStringValue('cropName', cropName);
    serializationData.setStringValue('mandiName', mandiName);
    serializationData.setStringValue('state', state);
    serializationData.setStringValue('district', district);
    serializationData.setIntValue('minPricePerQuintal', minPricePerQuintal);
    serializationData.setIntValue('modalPricePerQuintal', modalPricePerQuintal);
    serializationData.setIntValue('maxPricePerQuintal', maxPricePerQuintal);
    serializationData.setStringValue('priceUnit', priceUnit);
    serializationData.setStringValue('arrivalDate', arrivalDate);
    serializationData.setStringValue('commodityGrade', commodityGrade);
  }

  @override
  MarketPrice? deserialize(SerializationData serializationData, SerializationMode mode) {
    return MarketPrice(
      id: serializationData.getIntValue('id'),
      cropName: serializationData.getStringValue('cropName'),
      mandiName: serializationData.getStringValue('mandiName'),
      state: serializationData.getStringValue('state'),
      district: serializationData.getStringValue('district'),
      minPricePerQuintal: serializationData.getIntValue('minPricePerQuintal'),
      modalPricePerQuintal: serializationData.getIntValue('modalPricePerQuintal'),
      maxPricePerQuintal: serializationData.getIntValue('maxPricePerQuintal'),
      priceUnit: serializationData.getStringValue('priceUnit'),
      arrivalDate: serializationData.getStringValue('arrivalDate'),
      commodityGrade: serializationData.getStringValue('commodityGrade'),
    );
  }

  factory MarketPrice.fromJson(Map<String, dynamic> json) => MarketPrice(
    id: json['id'] as int?,
    cropName: json['cropName'] as String,
    mandiName: json['mandiName'] as String,
    state: json['state'] as String,
    district: json['district'] as String,
    minPricePerQuintal: json['minPricePerQuintal'] as int,
    modalPricePerQuintal: json['modalPricePerQuintal'] as int,
    maxPricePerQuintal: json['maxPricePerQuintal'] as int,
    priceUnit: json['priceUnit'] as String,
    arrivalDate: json['arrivalDate'] as String,
    commodityGrade: json['commodityGrade'] as String,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'cropName': cropName,
    'mandiName': mandiName,
    'state': state,
    'district': district,
    'minPricePerQuintal': minPricePerQuintal,
    'modalPricePerQuintal': modalPricePerQuintal,
    'maxPricePerQuintal': maxPricePerQuintal,
    'priceUnit': priceUnit,
    'arrivalDate': arrivalDate,
    'commodityGrade': commodityGrade,
  };
}
