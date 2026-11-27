import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../constants/api_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;

  ApiException(this.message, [this.statusCode]);

  @override
  String toString() => message;
}

class ApiClient {
  static const Duration timeoutDuration = Duration(seconds: 15);

  static Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  static Uri _buildUri(String endpoint, [Map<String, dynamic>? queryParams]) {
    final cleanEndpoint = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    final urlString = '${ApiConstants.baseUrl}$cleanEndpoint';
    final uri = Uri.parse(urlString);

    if (queryParams != null && queryParams.isNotEmpty) {
      return uri.replace(
        queryParameters: queryParams.map(
          (key, value) => MapEntry(key, value.toString()),
        ),
      );
    }
    return uri;
  }

  // Shared request runner to avoid duplicating timeout and socket error diagnostics
  static Future<dynamic> _executeRequest(Future<http.Response> Function() requestFn) async {
    try {
      final response = await requestFn().timeout(timeoutDuration);
      return _processResponse(response);
    } on SocketException catch (e) {
      final osDetail = e.osError != null
          ? '${e.osError!.message} (kode ${e.osError!.errorCode})'
          : e.message;
      throw ApiException(
        'Tidak dapat terhubung ke server backend (${ApiConstants.baseUrl}). Detail: $osDetail',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Terjadi kendala jaringan: ${e.toString()}');
    }
  }

  // GET Request
  static Future<dynamic> asyncGet(String endpoint, [Map<String, dynamic>? queryParams]) {
    final uri = _buildUri(endpoint, queryParams);
    return _executeRequest(() => http.get(uri, headers: _headers));
  }

  // POST Request
  static Future<dynamic> asyncPost(String endpoint, Map<String, dynamic> body) {
    final uri = _buildUri(endpoint);
    return _executeRequest(() => http.post(uri, headers: _headers, body: jsonEncode(body)));
  }

  // PUT Request
  static Future<dynamic> asyncPut(String endpoint, Map<String, dynamic> body) {
    final uri = _buildUri(endpoint);
    return _executeRequest(() => http.put(uri, headers: _headers, body: jsonEncode(body)));
  }

  // DELETE Request
  static Future<dynamic> asyncDelete(String endpoint) {
    final uri = _buildUri(endpoint);
    return _executeRequest(() => http.delete(uri, headers: _headers));
  }

  static dynamic _processResponse(http.Response response) {
    dynamic body;
    try {
      body = jsonDecode(response.body);
    } catch (_) {
      body = response.body;
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body;
    } else {
      String errorMessage = 'Terjadi kesalahan pada server';
      if (body is Map && body.containsKey('message')) {
        errorMessage = body['message'];
      }
      throw ApiException(errorMessage, response.statusCode);
    }
  }
}

