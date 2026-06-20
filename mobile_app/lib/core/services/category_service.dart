import 'api_client.dart';

class CategoryService {
  static final CategoryService _instance = CategoryService._internal();
  factory CategoryService() => _instance;
  CategoryService._internal();

  final ApiClient _api = ApiClient();

  /// Fetch all categories for the current user.
  Future<List<Map<String, dynamic>>> getCategories() async {
    final response = await _api.get<Map<String, dynamic>>('/categories/');

    final body = response.data!;
    if (body['success'] == true) {
      final categories = body['data']['categories'] as List;
      return categories.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load categories');
  }

  /// Create a new custom category.
  Future<String> createCategory(String name, String color) async {
    final response = await _api.post<Map<String, dynamic>>('/categories/', data: {
      'name': name,
      'color': color,
    });
    
    final body = response.data!;
    if (body['success'] == true) {
      return body['data']['category_id'] as String;
    }
    throw Exception('Failed to create category');
  }

  /// Update an existing custom category.
  Future<Map<String, dynamic>> updateCategory(String id, String name, String color) async {
    final response = await _api.put<Map<String, dynamic>>('/categories/$id', data: {
      'name': name,
      'color': color,
    });
    
    final body = response.data!;
    if (body['success'] == true) {
      return body['data']['category'] as Map<String, dynamic>;
    }
    throw Exception('Failed to update category');
  }

  /// Delete a custom category.
  Future<void> deleteCategory(String id) async {
    final response = await _api.delete<Map<String, dynamic>>('/categories/$id');
    
    final body = response.data!;
    if (body['success'] != true) {
      throw Exception('Failed to delete category');
    }
  }
}
