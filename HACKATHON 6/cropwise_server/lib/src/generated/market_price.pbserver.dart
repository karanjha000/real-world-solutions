part of 'market_price.dart';

// Server-side bridge code for MarketPrice.

/// Returns a new [MarketPricePb] instance wrapping the given [marketPrice].
MarketPricePb marketPriceToPb(MarketPrice marketPrice) =>
    MarketPricePb(marketPrice);

/// Decodes a [MarketPrice] from a ProtocolBuffer-encoded byte buffer.
MarketPrice marketPriceFromPbBuffer(Uint8List buffer) =>
    MarketPricePb.fromBuffer(buffer).marketPrice;
