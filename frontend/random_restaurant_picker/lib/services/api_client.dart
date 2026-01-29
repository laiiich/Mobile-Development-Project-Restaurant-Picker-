import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// Base API client for all HTTP requests
class ApiClient {
  // Base URL - Change this based on your platform
  // Android Emulator: http://10.0.2.2:8000
  // iOS Simulator: http://localhost:8000
  // Physical Device: http://YOUR_COMPUTER_IP:8000
  static const String baseUrl = 'http://10.0.2.2:8000';
  
  static const _storage = FlutterSecureStorage();
  static const _tokenKey = 'auth_token';

  /// Get stored authentication token
  static Future<String?> getToken() async {
    return await _storage.read(key: _tokenKey);
  }

  /// Save authentication token
  static Future<void> saveToken(String token) async {
    await _storage.write(key: _tokenKey, value: token);
  }

  /// Delete authentication token
  static Future<void> deleteToken() async {
    await _storage.delete(key: _tokenKey);
  }

  /// Check if user is authenticated
  static Future<bool> isAuthenticated() async {
    final token = await getToken();
    return token != null && token.isNotEmpty;
  }

  /// Get headers with authentication
  static Future<Map<String, String>> _getHeaders({bool includeAuth = true}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (includeAuth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// GET request
  static Future<http.Response> get(
    String endpoint, {
    bool requireAuth = true,
    Map<String, String>? queryParams,
  }) async {
    var uri = Uri.parse('$baseUrl$endpoint');
    if (queryParams != null) {
      uri = uri.replace(queryParameters: queryParams);
    }

    final headers = await _getHeaders(includeAuth: requireAuth);
    
    try {
      final response = await http.get(uri, headers: headers);
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// POST request
  static Future<http.Response> post(
    String endpoint, {
    required Map<String, dynamic> body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(includeAuth: requireAuth);

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// POST request with dynamic body (supports List or Map)
  static Future<http.Response> postJson(
    String endpoint, {
    required dynamic body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(includeAuth: requireAuth);

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// POST request with form data (for OAuth2 login)
  static Future<http.Response> postForm(
    String endpoint, {
    required Map<String, String> body,
    bool requireAuth = false,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(includeAuth: requireAuth);
    headers['Content-Type'] = 'application/x-www-form-urlencoded';

    try {
      final response = await http.post(
        uri,
        headers: headers,
        body: body,
      );
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// PUT request
  static Future<http.Response> put(
    String endpoint, {
    required Map<String, dynamic> body,
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(includeAuth: requireAuth);

    try {
      final response = await http.put(
        uri,
        headers: headers,
        body: jsonEncode(body),
      );
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// DELETE request
  static Future<http.Response> delete(
    String endpoint, {
    bool requireAuth = true,
  }) async {
    final uri = Uri.parse('$baseUrl$endpoint');
    final headers = await _getHeaders(includeAuth: requireAuth);

    try {
      final response = await http.delete(uri, headers: headers);
      return response;
    } catch (e) {
      throw ApiException('Network error: $e');
    }
  }

  /// Handle API response
  static dynamic handleResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      if (response.body.isEmpty) return {};
      return jsonDecode(response.body); // Can be Map or List
    } else {
      String errorMessage;
      try {
        final errorBody = jsonDecode(response.body);
        errorMessage = errorBody['detail'] ?? errorBody['message'] ?? 'Unknown error';
      } catch (e) {
        errorMessage = 'Server error: ${response.statusCode}';
      }
      throw ApiException(errorMessage, statusCode: response.statusCode);
    }
  }
}

/// Custom API Exception
class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;
}
