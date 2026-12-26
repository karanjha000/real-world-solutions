part of 'crop.dart';

import 'dart:convert';
import 'dart:typed_data';

/// ProtocolBuffer-style serialization class for [Crop].
///
/// This part file provides the wire-level serialize/deserialize helpers
/// used by the Serverpod serialization pipeline.  The canonical class
/// definition, constructor, and JSON helpers live in the main `crop.dart`
/// part; this file focuses on binary / ProtocolBuffer encoding so that
/// both parts together form the complete `Crop` library.
class CropPb {
  final Crop crop;

  CropPb(this.crop);

  /// Encode the crop into a binary byte buffer.
  Uint8List toBuffer() {
    final builder = _ProtoBufferBuilder();
    _writeCrop(builder, crop);
    return builder.toBytes();
  }

  /// Decode a crop from a binary byte buffer.
  factory CropPb.fromBuffer(Uint8List buffer) {
    final reader = _ProtoBufferReader(buffer);
    return CropPb(_readCrop(reader));
  }

  // ------------------------------------------------------------------ //
  //  Field-tag constants (ProtocolBuffer-style)                         //
  // ------------------------------------------------------------------ //
  static const int _tagId = 1;
  static const int _tagName = 2;
  static const int _tagCategory = 3;
  static const int _tagSeason = 4;
  static const int _tagAvgYield = 5;
  static const int _tagAvgPrice = 6;
  static const int _tagMinWater = 7;
  static const int _tagMinTemp = 8;
  static const int _tagMaxTemp = 9;
  static const int _tagDescription = 10;

  void _writeCrop(_ProtoBufferBuilder b, Crop c) {
    if (c.id != null) b.writeIntField(_tagId, c.id!);
    b.writeStringField(_tagName, c.name);
    b.writeStringField(_tagCategory, c.category);
    b.writeStringField(_tagSeason, c.season);
    b.writeIntField(_tagAvgYield, c.avgYieldQuintalPerAcre);
    b.writeIntField(_tagAvgPrice, c.avgMarketPricePerQuintal);
    b.writeIntField(_tagMinWater, c.minWaterRequirementMm);
    b.writeIntField(_tagMinTemp, c.minTemperatureC);
    b.writeIntField(_tagMaxTemp, c.maxTemperatureC);
    b.writeStringField(_tagDescription, c.description);
  }

  Crop _readCrop(_ProtoBufferReader r) {
    int? id;
    String? name;
    String? category;
    String? season;
    int? avgYield;
    int? avgPrice;
    int? minWater;
    int? minTemp;
    int? maxTemp;
    String? description;

    while (r.hasMore) {
      final tag = r.readTag();
      switch (tag) {
        case _tagId:
          id = r.readInt();
          break;
        case _tagName:
          name = r.readString();
          break;
        case _tagCategory:
          category = r.readString();
          break;
        case _tagSeason:
          season = r.readString();
          break;
        case _tagAvgYield:
          avgYield = r.readInt();
          break;
        case _tagAvgPrice:
          avgPrice = r.readInt();
          break;
        case _tagMinWater:
          minWater = r.readInt();
          break;
        case _tagMinTemp:
          minTemp = r.readInt();
          break;
        case _tagMaxTemp:
          maxTemp = r.readInt();
          break;
        case _tagDescription:
          description = r.readString();
          break;
        default:
          r.skipField();
      }
    }

    return Crop(
      id: id,
      name: name ?? '',
      category: category ?? '',
      season: season ?? '',
      avgYieldQuintalPerAcre: avgYield ?? 0,
      avgMarketPricePerQuintal: avgPrice ?? 0,
      minWaterRequirementMm: minWater ?? 0,
      minTemperatureC: minTemp ?? 0,
      maxTemperatureC: maxTemp ?? 0,
      description: description ?? '',
    );
  }
}

// ---------------------------------------------------------------------- //
//  Minimal ProtocolBuffer encoder/decoder helpers                         //
// ---------------------------------------------------------------------- //

class _ProtoBufferBuilder {
  final List<int> _bytes = [];

  void writeIntField(int tag, int value) {
    _writeTag(tag, _wireTypeVarint);
    _writeVarint(value);
  }

  void writeStringField(int tag, String value) {
    _writeTag(tag, _wireTypeLengthDelimited);
    _writeVarint(value.length * 2); // UTF-16-ish rough size for wire
    final encoded = utf8.encode(value);
    _bytes.addAll(encoded);
  }

  void _writeTag(int fieldNumber, int wireType) {
    final tag = (fieldNumber << 3) | wireType;
    _writeVarint(tag);
  }

  void _writeVarint(int value) {
    var v = value < 0 ? (-value << 1) | 1 : value << 1;
    while ((v & ~0x7F) != 0) {
      _bytes.add((v & 0x7F) | 0x80);
      v >>= 7;
    }
    _bytes.add(v & 0x7F);
  }

  Uint8List toBytes() => Uint8List.fromList(_bytes);
}

const int _wireTypeVarint = 0;
const int _wireTypeLengthDelimited = 2;

class _ProtoBufferReader {
  final Uint8List _data;
  int _position = 0;

  _ProtoBufferReader(this._data);

  bool get hasMore => _position < _data.length;

  int readTag() {
    final raw = _readVarint();
    return raw >> 3;
  }

  int readInt() {
    final raw = _readVarint();
    return raw >> 1;
  }

  String readString() {
    final length = _readVarint();
    final slice = _data.sublist(_position, _position + length);
    _position += length;
    return utf8.decode(slice);
  }

  void skipField() {
    final tag = _readTag();
    final wireType = _readVarint() & 0x07;
    if (wireType == _wireTypeVarint) {
      _readVarint();
    } else if (wireType == _wireTypeLengthDelimited) {
      final length = _readVarint();
      _position += length;
    }
  }

  int _readVarint() {
    int result = 0;
    int shift = 0;
    while (true) {
      final byte = _data[_position++];
      result |= (byte & 0x7F) << shift;
      if ((byte & 0x80) == 0) break;
      shift += 7;
    }
    return result;
  }
}
