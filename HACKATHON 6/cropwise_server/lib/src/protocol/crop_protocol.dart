/// CropWise Protocol Definition
///
/// This file defines the canonical serialization contract for all data
/// types exchanged between the CropWise Flutter client and the
/// Serverpod backend.  Every message that crosses the network boundary
/// must conform to one of the formats declared below.
///
/// --- Versioning ---
///   Protocol version: 1.0
///   Wire format: JSON-over-HTTP (REST) or Serverpod binary protocol
///   Content-Type for proto: application/x-cropwise-proto
// --------------------------------------------------------------------------
//  Model types
// --------------------------------------------------------------------------

/// Crop — agricultural crop reference record.
///
/// Serialized as JSON object with the following fields:
///   {
///     "id"                : int?,
///     "name"              : String,
///     "category"          : String,
///     "season"            : String,    // "Kharif" | "Rabi" | "Annual"
///     "avgYieldQuintalPerAcre"  : int,
///     "avgMarketPricePerQuintal": int,
///     "minWaterRequirementMm"   : int,
///     "minTemperatureC"         : int,
///     "maxTemperatureC"         : int,
///     "description"       : String
///   }
const String protocolCropType = 'crop';

/// MarketPrice — daily mandi-level market price record.
///
/// Serialized as JSON object with the following fields:
///   {
///     "id"                : int?,
///     "cropName"          : String,
///     "mandiName"         : String,
///     "state"             : String,
///     "district"          : String,
///     "minPricePerQuintal": int,
///     "modalPricePerQuintal": int,
///     "maxPricePerQuintal": int,
///     "priceUnit"         : String,    // e.g. "Rs/quintal"
///     "arrivalDate"       : String,    // ISO-8601 date "YYYY-MM-DD"
///     "commodityGrade"    : String
///   }
const String protocolMarketPriceType = 'market_price';

/// Farmer — registered farmer profile.
///
/// Serialized as JSON object:
///   {
///     "id"          : int?,
///     "fullName"    : String,
///     "phoneNumber" : String,   // unique, E.164 preferred
///     "email"       : String?,
///     "state"       : String,
///     "district"    : String,
///     "preferredCrops" : String?,  // comma-separated
///     "soilType"    : String?
///   }
const String protocolFarmerType = 'farmer';

/// AdvisoryRequest — farmer question submitted for expert advice.
///
/// Serialized as JSON object:
///   {
///     "id"        : int?,
///     "farmerId"  : int,
///     "cropName"  : String,
///     "season"    : String,
///     "question"  : String,
///     "status"    : String,     // "pending" | "answered" | "closed"
///     "response"  : String?,
///     "createdAt" : String      // ISO-8601
///   }
const String protocolAdvisoryRequestType = 'advisory_request';

/// ForumPost — community forum post by a farmer.
///
/// Serialized as JSON object:
///   {
///     "id"        : int?,
///     "authorName": String,
///     "title"     : String,
///     "body"      : String,
///     "tags"      : List<String>,
///     "likes"     : int,
///     "createdAt" : String      // ISO-8601
///   }
const String protocolForumPostType = 'forum_post';

// --------------------------------------------------------------------------
//  Endpoint request/response envelope types
// --------------------------------------------------------------------------

/// Generic envelope wrapping any endpoint response.
class ProtocolEnvelope<T> {
  final int version;
  final String type;
  final T data;
  final String? error;

  ProtocolEnvelope({
    required this.version,
    required this.type,
    required this.data,
    this.error,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      'version': version,
      'type': type,
    };
    if (error != null) map['error'] = error;
    // Serialize the data field depending on its type
    final dataJson = data is Map<String, dynamic>
        ? data
        : _serializeData(data);
    map['data'] = dataJson;
    return map;
  }

  factory ProtocolEnvelope.fromJson(Map<String, dynamic> json) {
    return ProtocolEnvelope(
      version: json['version'] as int,
      type: json['type'] as String,
      data: json['data'],
      error: json['error'] as String?,
    );
  }

  Map<String, dynamic> _serializeData(dynamic value) {
    if (value == null) return {};
    if (value is List) {
      return {'_list': value.map(_serializeData).toList()};
    }
    return <String, dynamic>{'_value': value.toString()};
  }
}

// --------------------------------------------------------------------------
//  Error codes
// --------------------------------------------------------------------------

/// Standard error codes returned by CropWise endpoints.
class CropWiseErrorCode {
  static const String badRequest = 'BAD_REQUEST';
  static const String notFound = 'NOT_FOUND';
  static const String unauthorized = 'UNAUTHORIZED';
  static const String serverError = 'SERVER_ERROR';
  static const String databaseError = 'DATABASE_ERROR';
  static const String validationError = 'VALIDATION_ERROR';
}

/// Standard error response structure.
class CropWiseError {
  final String code;
  final String message;
  final Map<String, dynamic>? details;

  CropWiseError({
    required this.code,
    required this.message,
    this.details,
  });

  Map<String, dynamic> toJson() => {
        'code': code,
        'message': message,
        if (details != null) 'details': details,
      };

  factory CropWiseError.fromJson(Map<String, dynamic> json) => CropWiseError(
        code: json['code'] as String,
        message: json['message'] as String,
        details: json['details'] as Map<String, dynamic>?,
      );

  @override
  String toString() => 'CropWiseError($code: $message)';
}

// --------------------------------------------------------------------------
//  Serialization helpers
// --------------------------------------------------------------------------

/// Utility class providing JSON <-> Dart conversion for all protocol types.
class CropWiseProtocolSerializer {
  static String cropToJson(Crop crop) => jsonEncode(crop.toJson());
  static Crop cropFromJson(String jsonStr) => Crop.fromJson(jsonDecode(jsonStr));

  static String marketPriceToJson(MarketPrice mp) => jsonEncode(mp.toJson());
  static MarketPrice marketPriceFromJson(String jsonStr) =>
      MarketPrice.fromJson(jsonDecode(jsonStr));

  static String envelopeToJson(ProtocolEnvelope<dynamic> envelope) =>
      jsonEncode(envelope.toJson());

  static ProtocolEnvelope<dynamic> envelopeFromJson(String jsonStr) =>
      ProtocolEnvelope<dynamic>.fromJson(jsonDecode(jsonStr));
}
