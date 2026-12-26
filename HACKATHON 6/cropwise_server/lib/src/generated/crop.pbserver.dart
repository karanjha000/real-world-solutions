part of 'crop.dart';

// Server-side bridge code for Crop.

/// Returns a new [CropPb] instance wrapping the given [crop].
CropPb cropToPb(Crop crop) => CropPb(crop);

/// Decodes a [Crop] from a ProtocolBuffer-encoded byte buffer.
Crop cropFromPbBuffer(Uint8List buffer) =>
    CropPb.fromBuffer(buffer).crop;
