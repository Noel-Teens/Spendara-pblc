import 'api_client.dart';

class DashboardService {
  static final DashboardService _instance = DashboardService._internal();
  factory DashboardService() => _instance;
  DashboardService._internal();

  final ApiClient _api = ApiClient();

  /// Fetch monthly summary (total, top category, daily avg, count).
  Future<Map<String, dynamic>> getSummary() async {
    final response = await _api.get<Map<String, dynamic>>('/dashboard/summary');
    final body = response.data!;
    if (body['success'] == true) return body['data'] as Map<String, dynamic>;
    throw Exception('Failed to load summary');
  }

  /// Fetch category breakdown for a month.
  Future<List<Map<String, dynamic>>> getCategoryBreakdown({int? month, int? year}) async {
    final params = <String, dynamic>{};
    if (month != null) params['month'] = month;
    if (year != null) params['year'] = year;

    final response = await _api.get<Map<String, dynamic>>(
      '/dashboard/categories',
      queryParameters: params,
    );
    final body = response.data!;
    if (body['success'] == true) {
      return (body['data']['categories'] as List).cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load category breakdown');
  }

  /// Fetch monthly spending trend (last N months).
  Future<List<Map<String, dynamic>>> getMonthlyTrend({int months = 6}) async {
    final response = await _api.get<Map<String, dynamic>>(
      '/dashboard/trend',
      queryParameters: {'months': months},
    );
    final body = response.data!;
    if (body['success'] == true) {
      return (body['data']['trend'] as List).cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load trends');
  }
}
