import 'package:flutter/material.dart';
import 'package:cropwise_flutter/models/crop.dart';
import 'package:cropwise_flutter/models/market_price.dart';
import 'package:cropwise_flutter/services/api_client.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ApiClient _api = ApiClient();
  final TextEditingController _controller = TextEditingController();
  List<Crop>? _cropResults;
  List<MarketPrice>? _priceResults;
  bool _loading = false;
  bool _hasSearched = false;
  String? _error;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _performSearch(String query) async {
    if (query.trim().isEmpty) {
      setState(() { _cropResults = null; _priceResults = null; _hasSearched = false; });
      return;
    }
    setState(() { _loading = true; _hasSearched = true; _error = null; _cropResults = null; _priceResults = null; });
    try {
      final crops = _api.searchCrops(query);
      final allPrices = await _api.getMarketPrices();
      final q = query.toLowerCase();
      final filteredPrices = allPrices.where((p) =>
        p.cropName.toLowerCase().contains(q) ||
        p.mandiName.toLowerCase().contains(q) ||
        p.state.toLowerCase().contains(q) ||
        p.district.toLowerCase().contains(q)
      ).toList();
      final cropData = await crops;
      if (mounted) setState(() { _cropResults = cropData; _priceResults = filteredPrices; });
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          style: const TextStyle(fontSize: 16),
          decoration: InputDecoration(
            hintText: 'Search crops, markets, crops...',
            hintStyle: TextStyle(color: Colors.grey[500]),
            border: InputBorder.none,
            suffixIcon: _loading
                ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)))
                : IconButton(icon: const Icon(Icons.search), onPressed: () => _performSearch(_controller.text)),
          ),
          textInputAction: TextInputAction.search,
          onSubmitted: _performSearch,
        ),
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_error != null) return _ErrorView(message: _error!, onRetry: () => _performSearch(_controller.text));
    if (!_hasSearched) return _EmptySearchView();
    if (_cropResults == null && _priceResults == null) return _NoResultsView();

    final hasCrops = _cropResults != null && _cropResults!.isNotEmpty;
    final hasPrices = _priceResults != null && _priceResults!.isNotEmpty;

    if (!hasCrops && !hasPrices) return _NoResultsView();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (hasCrops) ...[
          Text('Crops (${_cropResults!.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._cropResults!.map((crop) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(backgroundColor: const Color(0xFFE8F5E9), child: Text(crop.name[0])),
              title: Text(crop.name, style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('${crop.category} · ${crop.season}'),
              trailing: Text('₹${crop.avgMarketPricePerQuintal}/qtl', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
            ),
          )),
          const SizedBox(height: 16),
        ],
        if (hasPrices) ...[
          Text('Market Prices (${_priceResults!.length})', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          ..._priceResults!.map((p) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              title: Text(p.mandiName, style: const TextStyle(fontWeight: FontWeight.w500)),
              subtitle: Text('${p.cropName} · ${p.district}, ${p.state}'),
              trailing: Text('₹${p.modalPricePerQuintal}', style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32))),
            ),
          )),
        ],
      ],
    );
  }
}

class _EmptySearchView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('Start typing to search', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
          const SizedBox(height: 8),
          Text('Search crops, mandis, states, and more', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ]),
      ),
    );
  }
}

class _NoResultsView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('No results found', style: TextStyle(color: Colors.grey[700], fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text('Try a different search term', style: TextStyle(color: Colors.grey[500], fontSize: 13)),
        ]),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.wifi_off_rounded, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text('Connection error', style: TextStyle(color: Colors.grey[700], fontSize: 16, fontWeight: FontWeight.w500)),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Colors.grey[500], fontSize: 13), textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton.icon(onPressed: onRetry, icon: const Icon(Icons.refresh), label: const Text('Retry')),
        ]),
      ),
    );
  }
}
