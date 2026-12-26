import 'dart:convert';
import 'package:cropwise_server/src/generated/crop_endpoints.dart';
import 'package:serverpod/serverpod.dart';

class RestHandler {
  static Future<ServerpodHttpResponse> handle(ServerpodHttpRequest request) async {
    final endpoint = CropEndpoints();
    final session = request.session;
    final path = request.url.path;
    final method = request.method.toUpperCase();

    try {
      if (method == 'GET' && path == '/crop/list') {
        final filter = request.url.queryParameters['seasonFilter'];
        final crops = await endpoint.listCrops(session, seasonFilter: filter);
        return _jsonResponse(request, crops);
      }
      if (method == 'GET' && path == '/crop/get') {
        final name = request.url.queryParameters['name'] ?? '';
        final crop = await endpoint.getCrop(session, name);
        return crop == null ? _notFound(request) : _jsonResponse(request, crop);
      }
      if (method == 'POST' && path == '/crop/recommend') {
        final body = await request.body;
        final data = jsonDecode(body) as Map<String, dynamic>;
        final crops = await endpoint.recommendCrops(
          session,
          season: data['season'] as String,
          availableWaterMm: data['availableWaterMm'] as int,
          avgMinTempC: data['avgMinTempC'] as int,
          avgMaxTempC: data['avgMaxTempC'] as int,
        );
        return _jsonResponse(request, crops);
      }
      if (method == 'GET' && path == '/crop/search') {
        final q = request.url.queryParameters['q'] ?? '';
        final crops = await endpoint.searchCrops(session, q);
        return _jsonResponse(request, crops);
      }
      if (method == 'GET' && path == '/market/prices') {
        final prices = await endpoint.getMarketPrices(
          session,
          cropName: request.url.queryParameters['cropName'],
          state: request.url.queryParameters['state'],
          district: request.url.queryParameters['district'],
        );
        return _jsonResponse(request, prices);
      }
      if (method == 'GET' && path == '/market/compare') {
        final cropName = request.url.queryParameters['cropName'] ?? '';
        final prices = await endpoint.compareCropPrices(session, cropName);
        return _jsonResponse(request, prices);
      }
      if (method == 'GET' && path == '/market/crops') {
        final crops = await endpoint.getAvailableCrops(session);
        return _jsonResponse(request, crops);
      }
      return _notFound(request);
    } catch (e, st) {
      Logging().error('REST handler error', error: e, stackTrace: st);
      return ServerpodHttpResponse(
        statusCode: 500,
        body: jsonEncode({'error': e.toString()}),
        headers: {'Content-Type': 'application/json'},
      );
    }
  }

  static ServerpodHttpResponse _jsonResponse(ServerpodHttpRequest req, dynamic data) {
    return ServerpodHttpResponse(
      statusCode: 200,
      body: jsonEncode(data),
      headers: {'Content-Type': 'application/json'},
    );
  }

  static ServerpodHttpResponse _notFound(ServerpodHttpRequest req) {
    return ServerpodHttpResponse(
      statusCode: 404,
      body: jsonEncode({'error': 'Not Found', 'path': req.url.path}),
      headers: {'Content-Type': 'application/json'},
    );
  }
}
