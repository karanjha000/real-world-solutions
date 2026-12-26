part of 'crop_endpoints.dart';

import 'package:serverpod/serverpod.dart';

/// ProtocolBuffer-style message definitions for CropEndpoints.
///
/// Each class wraps the parameters and return types of an endpoint method
/// so that calls can be serialized over the wire using ProtocolBuffer
/// encoding.  These classes mirror the endpoint signatures in
/// [CropEndpoints] and make it easy to version the API without changing
/// the underlying method signatures.
// --------------------------------------------------------------------------
//  Request / Response wrappers
// --------------------------------------------------------------------------

/// Request message for the `listCrops` endpoint.
class ListCropsRequest implements SerializableEntity {
  String? seasonFilter;

  ListCropsRequest({this.seasonFilter});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('seasonFilter', seasonFilter);
  }

  @override
  ListCropsRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return ListCropsRequest(
      seasonFilter: serializationData.getStringValue('seasonFilter'),
    );
  }
}

/// Response envelope for `listCrops`.
class ListCropsResponse implements SerializableEntity {
  List<Crop> crops;

  ListCropsResponse(this.crops);

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setIntValue('cropCount', crops.length);
    for (var i = 0; i < crops.length; i++) {
      crops[i].serialize(SerializationData()
        ..setStringValue('crop_$i', ''));
    }
  }

  @override
  ListCropsResponse? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    final count = serializationData.getIntValue('cropCount') ?? 0;
    final result = <Crop>[];
    for (var i = 0; i < count; i++) {
      final data = SerializationData()
        ..setStringValue('crop_$i', '');
      final crop = Crop().deserialize(data, mode);
      if (crop != null) result.add(crop);
    }
    return ListCropsResponse(result);
  }
}

/// Request message for the `getCrop` endpoint.
class GetCropRequest implements SerializableEntity {
  int id;

  GetCropRequest({required this.id});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setIntValue('id', id);
  }

  @override
  GetCropRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return GetCropRequest(
      id: serializationData.getIntValue('id') ?? 0,
    );
  }
}

/// Request message for the `recommendCrops` endpoint.
class RecommendCropsRequest implements SerializableEntity {
  String season;
  int availableWaterMm;
  int avgMinTempC;
  int avgMaxTempC;

  RecommendCropsRequest({
    required this.season,
    required this.availableWaterMm,
    required this.avgMinTempC,
    required this.avgMaxTempC,
  });

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('season', season);
    serializationData.setIntValue('availableWaterMm', availableWaterMm);
    serializationData.setIntValue('avgMinTempC', avgMinTempC);
    serializationData.setIntValue('avgMaxTempC', avgMaxTempC);
  }

  @override
  RecommendCropsRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return RecommendCropsRequest(
      season: serializationData.getStringValue('season') ?? '',
      availableWaterMm: serializationData.getIntValue('availableWaterMm') ?? 0,
      avgMinTempC: serializationData.getIntValue('avgMinTempC') ?? 0,
      avgMaxTempC: serializationData.getIntValue('avgMaxTempC') ?? 0,
    );
  }
}

/// Request message for the `searchCrops` endpoint.
class SearchCropsRequest implements SerializableEntity {
  String query;

  SearchCropsRequest({required this.query});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('query', query);
  }

  @override
  SearchCropsRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return SearchCropsRequest(
      query: serializationData.getStringValue('query') ?? '',
    );
  }
}

/// Request message for the `getMarketPrices` endpoint.
class GetMarketPricesRequest implements SerializableEntity {
  String? cropName;
  String? state;
  String? district;

  GetMarketPricesRequest({this.cropName, this.state, this.district});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('cropName', cropName);
    serializationData.setStringValue('state', state);
    serializationData.setStringValue('district', district);
  }

  @override
  GetMarketPricesRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return GetMarketPricesRequest(
      cropName: serializationData.getStringValue('cropName'),
      state: serializationData.getStringValue('state'),
      district: serializationData.getStringValue('district'),
    );
  }
}

/// Request message for the `compareCropPrices` endpoint.
class CompareCropPricesRequest implements SerializableEntity {
  String cropName;

  CompareCropPricesRequest({required this.cropName});

  @override
  void serialize(SerializationData serializationData) {
    serializationData.setStringValue('cropName', cropName);
  }

  @override
  CompareCropPricesRequest? deserialize(
      SerializationData serializationData, SerializationMode mode) {
    return CompareCropPricesRequest(
      cropName: serializationData.getStringValue('cropName') ?? '',
    );
  }
}

// --------------------------------------------------------------------------
//  Protocol-level metadata
// --------------------------------------------------------------------------

/// Serialization format version for all CropWise endpoint messages.
const int cropWiseProtocolVersion = 1;

/// MIME type used for ProtocolBuffer-encoded payloads.
const String cropWiseProtoMimeType = 'application/x-cropwise-proto';
