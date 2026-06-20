import 'package:dio/dio.dart';
import 'api_client.dart';

class AiService {
  static final AiService _instance = AiService._internal();
  factory AiService() => _instance;
  AiService._internal();

  final ApiClient _api = ApiClient();

  /// Generate spending insights for the current user.
  Future<Map<String, dynamic>> getInsights() async {
    final response =
        await _api.get<Map<String, dynamic>>('/ai/insights');
    final body = response.data!;
    if (body['success'] == true) return body['data'] as Map<String, dynamic>;
    throw Exception('Failed to load insights');
  }

  /// Send a chat message and receive an AI response.
  Future<Map<String, dynamic>> sendChatMessage(String message) async {
    final response = await _api.post<Map<String, dynamic>>(
      '/ai/chat',
      data: {'message': message},
    );
    final body = response.data!;
    if (body['success'] == true) return body['data'] as Map<String, dynamic>;
    throw Exception('Failed to send message');
  }

  /// Send a chat message and stream the response.
  Stream<String> sendChatStream(String message) async* {
    try {
      final response = await _api.dio.post(
        '/ai/chat/stream',
        data: {'message': message},
        options: Options(responseType: ResponseType.stream),
      );

      final stream = response.data.stream as Stream<List<int>>;
      await for (final chunk in stream) {
        yield String.fromCharCodes(chunk);
      }
    } catch (e) {
      throw Exception('Streaming failed: $e');
    }
  }

  /// Get the user's chat history.
  Future<List<Map<String, dynamic>>> getChatHistory() async {
    final response =
        await _api.get<Map<String, dynamic>>('/ai/chat/history');
    final body = response.data!;
    if (body['success'] == true) {
      return (body['data']['messages'] as List)
          .cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load chat history');
  }

  /// Clear the user's chat history.
  Future<void> clearChatHistory() async {
    final response =
        await _api.delete<Map<String, dynamic>>('/ai/chat/history');
    final body = response.data!;
    if (body['success'] != true) {
      throw Exception('Failed to clear chat history');
    }
  }

  /// Get AI-generated budget recommendations.
  Future<Map<String, dynamic>> getBudgetRecommendations() async {
    final response =
        await _api.get<Map<String, dynamic>>('/ai/budget-recommendations');
    final body = response.data!;
    if (body['success'] == true) return body['data'] as Map<String, dynamic>;
    throw Exception('Failed to load budget recommendations');
  }
}
