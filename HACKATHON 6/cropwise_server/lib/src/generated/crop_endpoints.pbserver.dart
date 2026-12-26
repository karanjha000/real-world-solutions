part of 'crop_endpoints.dart';

// Server-side bridge code for CropEndpoints.
// Provides helpers for serializing/deserializing endpoint calls
// using the ProtocolBuffer format defined in crop_endpoints.pb.dart.

/// Creates a new [CropPb] from a [Crop] instance for wire transfer.
CropPb cropEndpointsCropToPb(Crop crop) => CropPb(crop);

/// Decodes a [Crop] from a ProtocolBuffer byte buffer.
Crop cropEndpointsCropFromPb(Uint8List buffer) =>
    CropPb.fromBuffer(buffer).crop;
