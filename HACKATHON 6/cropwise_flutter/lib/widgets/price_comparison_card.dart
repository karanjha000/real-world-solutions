import 'package:flutter/material.dart';
import 'package:cropwise_flutter/models/market_price.dart';

class PriceComparisonCard extends StatelessWidget {
  final List<MarketPrice> prices;

  const PriceComparisonCard({super.key, required this.prices});

  @override
  Widget build(BuildContext context) {
    final bestPrice = prices.reduce((a, b) => a.modalPricePerQuintal > b.modalPricePerQuintal ? a : b);
    final worstPrice = prices.reduce((a, b) => a.modalPricePerQuintal < b.modalPricePerQuintal ? a : b);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Price Comparison', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(12)),
                  child: Text('${prices.length} mandis', style: const TextStyle(color: Color(0xFF2E7D32), fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ...prices.map((p) => _priceRow(p, p == bestPrice, p == worstPrice, worstPrice.modalPricePerQuintal)),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(8)),
              child: Row(children: [
                const Icon(Icons.recommend, color: Color(0xFF2E7D32), size: 18),
                const SizedBox(width: 8),
                Expanded(child: Text('Best: ${bestPrice.mandiName} at ₹${bestPrice.modalPricePerQuintal}/qtl', style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
              ]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceRow(MarketPrice p, bool isBest, bool isWorst, int worstModalPrice) {
    final diff = p.modalPricePerQuintal - worstModalPrice;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p.mandiName, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${p.district} · ${p.arrivalDate}', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
          ])),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: isBest ? const Color(0xFFE8F5E9) : isWorst ? const Color(0xFFFFEBEE) : Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('₹${p.modalPricePerQuintal}', style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isBest ? const Color(0xFF2E7D32) : isWorst ? const Color(0xFFD32F2F) : Colors.black87,
              fontSize: 14,
            )),
          ),
          if (diff > 0) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(color: const Color(0xFFE8F5E9), borderRadius: BorderRadius.circular(6)),
              child: Text('+₹$diff', style: const TextStyle(color: Color(0xFF2E7D32), fontSize: 11, fontWeight: FontWeight.w600)),
            ),
          ],
        ],
      ),
    );
  }
}
