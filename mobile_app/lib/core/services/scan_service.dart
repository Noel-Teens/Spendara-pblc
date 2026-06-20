import 'dart:io';
import 'package:dio/dio.dart';
import 'api_client.dart';

class ScanService {
  static final ScanService _instance = ScanService._internal();
  factory ScanService() => _instance;
  ScanService._internal();

  final ApiClient _api = ApiClient();

  /// Upload receipt image and get parsed data
  /// Returns structured expense data extracted from receipt
  Future<Map<String, dynamic>> scanReceipt(File imageFile) async {
    // Create multipart request
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(
        imageFile.path,
        filename: 'receipt_${DateTime.now().millisecondsSinceEpoch}.jpg',
      ),
    });

    final response = await _api.post<Map<String, dynamic>>(
      '/expenses/scan',
      data: formData,
    );

    final body = response.data!;
    if (body['success'] == true) {
      return body['data'] as Map<String, dynamic>;
    }
    throw Exception('Failed to scan receipt');
  }
}
