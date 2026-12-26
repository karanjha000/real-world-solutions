import 'dart:convert';
import 'package:cropwise_flutter/models/crop.dart';
import 'package:cropwise_flutter/models/market_price.dart';
import 'package:http/http.dart' as http;

class ApiClient {
  static const _baseUrl = String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:8080');

  Future<List<Crop>> listCrops({String? seasonFilter}) async {
    final qs = seasonFilter != null ? '?seasonFilter=${Uri.encodeComponent(seasonFilter)}' : '';
    final res = await http.get(Uri.parse('$_baseUrl/crop/list$qs'));
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return list.map((e) => Crop.fromJson(e)).toList();
  }

  Future<Crop?> getCrop(String name) async {
    final res = await http.get(Uri.parse('$_baseUrl/crop/get?name=${Uri.encodeComponent(name)}'));
    if (res.statusCode != 200) return null;
    return Crop.fromJson(jsonDecode(res.body));
  }

  Future<List<Crop>> recommendCrops({
    required String season,
    required int availableWaterMm,
    required int avgMinTempC,
    required int avgMaxTempC,
  }) async {
    final res = await http.post(Uri.parse('$_baseUrl/crop/recommend'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'season': season,
        'availableWaterMm': availableWaterMm,
        'avgMinTempC': avgMinTempC,
        'avgMaxTempC': avgMaxTempC,
      }),
    );
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return list.map((e) => Crop.fromJson(e)).toList();
  }

  Future<List<Crop>> searchCrops(String query) async {
    final res = await http.get(Uri.parse('$_baseUrl/crop/search?q=${Uri.encodeComponent(query)}'));
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return list.map((e) => Crop.fromJson(e)).toList();
  }

  Future<List<MarketPrice>> getMarketPrices({String? cropName, String? state, String? district}) async {
    final params = <String, String>{};
    if (cropName != null) params['cropName'] = cropName;
    if (state != null) params['state'] = state;
    if (district != null) params['district'] = district;
    final uri = Uri.parse('$_baseUrl/market/prices').replace(queryParameters: params);
    final res = await http.get(uri);
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return list.map((e) => MarketPrice.fromJson(e)).toList();
  }

  Future<List<MarketPrice>> compareCropPrices(String cropName) async {
    final res = await http.get(Uri.parse('$_baseUrl/market/compare?cropName=${Uri.encodeComponent(cropName)}'));
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return list.map((e) => MarketPrice.fromJson(e)).toList();
  }

  Future<List<String>> getAvailableCrops() async {
    final res = await http.get(Uri.parse('$_baseUrl/market/crops'));
    if (res.statusCode != 200) throw Exception('Failed: ${res.statusCode}');
    final List list = jsonDecode(res.body);
    return List<String>.from(list);
  }
}
