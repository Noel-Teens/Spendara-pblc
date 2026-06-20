import 'api_client.dart';

class RecurringService {
  final ApiClient _apiClient = ApiClient();

  /// Create a new recurring rule
  Future<Map<String, dynamic>> createRule(Map<String, dynamic> data) async {
    try {
      final response = await _apiClient.post('/api/recurring', data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  /// Get all recurring rules for current user
  Future<List<dynamic>> getRules() async {
    try {
      final response = await _apiClient.get('/api/recurring');
      return response.data['data']['rules'] ?? [];
    } catch (e) {
      rethrow;
    }
  }

  /// Delete a recurring rule
  Future<void> deleteRule(String id) async {
    try {
      await _apiClient.delete('/api/recurring/$id');
    } catch (e) {
      rethrow;
    }
  }

  /// Sync recurring rules (Lazy Evaluation Trigger)
  Future<void> syncRules() async {
    try {
      await _apiClient.post('/api/recurring/sync');
    } catch (e) {
      rethrow;
    }
  }
}
