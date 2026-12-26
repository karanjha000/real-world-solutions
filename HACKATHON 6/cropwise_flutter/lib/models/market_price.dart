class MarketPrice {
  final int? id;
  final String cropName;
  final String mandiName;
  final String state;
  final String district;
  final int minPricePerQuintal;
  final int modalPricePerQuintal;
  final int maxPricePerQuintal;
  final String priceUnit;
  final String arrivalDate;
  final String commodityGrade;

  const MarketPrice({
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
