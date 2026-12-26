import 'package:serverpod/serverpod.dart';

class AnalyticsEndpoint extends Endpoint {
  Future<Map<String, dynamic>> getStats(Session session) async {
    final count = await session.dbConnection.connection?.query('SELECT COUNT(*) FROM soundscapes');
    final users = await session.dbConnection.connection?.query('SELECT COUNT(*) FROM users');
    final avgConf = await session.dbConnection.connection?.query('SELECT AVG(confidence) FROM soundscapes');
    return {
      'totalRecordings': count?.first[0] ?? 0,
      'totalUsers': users?.first[0] ?? 0,
      'avgConfidence': avgConf?.first[0] ?? 0.0,
    };
  }
}
