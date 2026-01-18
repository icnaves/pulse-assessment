import 'dart:convert';
import 'dart:io';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../utils/api_exception.dart';
import '../utils/constants.dart';

class ApiService {
  static const String baseUrl = AppConstants.baseUrl;

  
  Future<List<Map<String, dynamic>>> getMarketData() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/market-data'))
          .timeout(const Duration(seconds: 10));

      if (response.statusCode != 200) {
        throw ApiException(
          'Server error',
          statusCode: response.statusCode,
        );
      }

      final decoded = json.decode(response.body);

      if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
        throw const ApiException('Invalid API response format');
      }

      return List<Map<String, dynamic>>.from(decoded['data']);
    } on SocketException {
      throw const ApiException('No internet connection');
    } on TimeoutException {
      throw const ApiException('Request timed out');
    } on FormatException {
      throw const ApiException('Failed to parse server response');
    }
  }

}
