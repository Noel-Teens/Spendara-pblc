import 'api_client.dart';

class ExpenseService {
  static final ExpenseService _instance = ExpenseService._internal();
  factory ExpenseService() => _instance;
  ExpenseService._internal();

  final ApiClient _api = ApiClient();

  /// Fetch all expenses, with optional filters.
  Future<List<Map<String, dynamic>>> getExpenses({
    String? categoryId,
    String? startDate,
    String? endDate,
    String? query,
  }) async {
    final params = <String, dynamic>{};
    if (categoryId != null) params['category_id'] = categoryId;
    if (startDate != null) params['start_date'] = startDate;
    if (endDate != null) params['end_date'] = endDate;
    if (query != null && query.isNotEmpty) params['q'] = query;

    final response = await _api.get<Map<String, dynamic>>(
      '/expenses/',
      queryParameters: params,
    );

    final body = response.data!;
    if (body['success'] == true) {
      final expenses = body['data']['expenses'] as List;
      return expenses.cast<Map<String, dynamic>>();
    }
    throw Exception('Failed to load expenses');
  }

  /// Create a new expense.
  Future<String> createExpense({
    required double amount,
    required String categoryId,
    required String merchant,
    required String date,
    String? paymentMethod,
    String? notes,
  }) async {
    final data = <String, dynamic>{
      'amount': amount,
      'category_id': categoryId,
      'merchant': merchant,
      'date': date,
    };
    if (paymentMethod != null) data['payment_method'] = paymentMethod;
    if (notes != null && notes.isNotEmpty) data['notes'] = notes;

    final response = await _api.post<Map<String, dynamic>>(
      '/expenses/',
      data: data,
    );

    final body = response.data!;
    if (body['success'] == true) {
      return body['data']['expense_id'] as String;
    }
    throw Exception('Failed to create expense');
  }

  /// Update an existing expense (partial update).
  Future<void> updateExpense(String expenseId, Map<String, dynamic> fields) async {
    final response = await _api.put<Map<String, dynamic>>(
      '/expenses/$expenseId',
      data: fields,
    );

    final body = response.data!;
    if (body['success'] != true) {
      throw Exception('Failed to update expense');
    }
  }

  /// Delete an expense.
  Future<void> deleteExpense(String expenseId) async {
    final response = await _api.delete<Map<String, dynamic>>(
      '/expenses/$expenseId',
    );

    final body = response.data!;
    if (body['success'] != true) {
      throw Exception('Failed to delete expense');
    }
  }
}
