part of 'market_price.dart';

import 'dart:convert';
import 'dart:typed_data';

/// ProtocolBuffer-style serialization class for [MarketPrice].
///
/// This part file provides wire-level serialize/deserialize helpers used by
/// the Serverpod serialization pipeline. The canonical class definition,
/// constructor, and JSON helpers live in the main `market_price.dart` part;
/// this file focuses on binary / ProtocolBuffer encoding.
class MarketPricePb {
  final MarketPrice marketPrice;

  MarketPricePb(this.marketPrice);

  Uint8List toBuffer() {
    final builder = _ProtoBufferBuilder();
    _writeMarketPrice(builder, marketPrice);
    return builder.toBytes();
  }

  factory MarketPricePb.fromBuffer(Uint8List buffer) {
    final reader = _ProtoBufferReader(buffer);
    return MarketPricePb(_readMarketPrice(reader));
  }

  // ------------------------------------------------------------------ //
  //  Field-tag constants (ProtocolBuffer-style)                         //
  // ------------------------------------------------------------------ //
  static const int _tagId = 1;
  static const int _tagCropName = 2;
  static const int _tagMandiName = 3;
  static const int _tagState = 4;
  static const int _tagDistrict = 5;
  static const int _tagMinPrice = 6;
  static const int _tagModalPrice = 7;
  static const int _tagMaxPrice = 8;
  static const int _tagPriceUnit = 9;
  static const int _tagArrivalDate = 10;
  static const int _tagGrade = 11;

  void _writeMarketPrice(_ProtoBufferBuilder b, MarketPrice mp) {
    if (mp.id != null) b.writeIntField(_tagId, mp.id!);
    b.writeStringField(_tagCropName, mp.cropName);
    b.writeStringField(_tagMandiName, mp.mandiName);
    b.writeStringField(_tagState, mp.state);
    b.writeStringField(_tagDistrict, mp.district);
    b.writeIntField(_tagMinPrice, mp.minPricePerQuintal);
    b.writeIntField(_tagModalPrice, mp.modalPricePerQuintal);
    b.writeIntField(_tagMaxPrice, mp.maxPricePerQuintal);
    b.writeStringField(_tagPriceUnit, mp.priceUnit);
    b.writeStringField(_tagArrivalDate, mp.arrivalDate);
    b.writeStringField(_tagGrade, mp.commodityGrade);
  }

  MarketPrice _readMarketPrice(_ProtoBufferReader r) {
    int? id;
    String? cropName;
    String? mandiName;
    String? state;
    String? district;
    int? minPrice;
    int? modalPrice;
    int? maxPrice;
    String? priceUnit;
    String? arrivalDate;
    String? grade;

    while (r.hasMore) {
      final tag = r.readTag();
      switch (tag) {
        case _tagId:
          id = r.readInt();
          break;
        case _tagCropName:
          cropName = r.readString();
          break;
        case _tagMandiName:
          mandiName = r.readString();
          break;
        case _tagState:
          state = r.readString();
          break;
        case _tagDistrict:
          district = r.readString();
          break;
        case _tagMinPrice:
          minPrice = r.readInt();
          break;
        case _tagModalPrice:
          modalPrice = r.readInt();
          break;
        case _tagMaxPrice:
          maxPrice = r.readInt();
          break;
        case _tagPriceUnit:
          priceUnit = r.readString();
          break;
        case _tagArrivalDate:
          arrivalDate = r.readString();
          break;
        case _tagGrade:
          grade = r.readString();
          break;
        default:
          r.skipField();
      }
    }

    return MarketPrice(
      id: id,
      cropName: cropName ?? '',
      mandiName: mandiName ?? '',
      state: state ?? '',
      district: district ?? '',
      minPricePerQuintal: minPrice ?? 0,
      modalPricePerQuintal: modalPrice ?? 0,
      maxPricePerQuintal: maxPrice ?? 0,
      priceUnit: priceUnit ?? '',
      arrivalDate: arrivalDate ?? '',
      commodityGrade: grade ?? '',
    );
  }
}
