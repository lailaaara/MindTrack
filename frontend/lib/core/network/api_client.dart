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

  // GET Request
  static Future<dynamic> asyncGet(String endpoint, [Map<String, dynamic>? queryParams]) async {
    try {
      final uri = _buildUri(endpoint, queryParams);
      final response = await http.get(uri, headers: _headers).timeout(timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        'Tidak dapat terhubung ke server backend (${ApiConstants.baseUrl}). Pastikan backend Node.js sedang berjalan.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Terjadi kendala jaringan: ${e.toString()}');
    }
  }

  // POST Request
  static Future<dynamic> asyncPost(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await http
          .post(uri, headers: _headers, body: jsonEncode(body))
          .timeout(timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        'Gagal mengirim data. Pastikan server backend MindTrack aktif.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Terjadi kendala jaringan: ${e.toString()}');
    }
  }

  // PUT Request
  static Future<dynamic> asyncPut(String endpoint, Map<String, dynamic> body) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await http
          .put(uri, headers: _headers, body: jsonEncode(body))
          .timeout(timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        'Gagal memperbarui data. Periksa koneksi backend.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Terjadi kendala jaringan: ${e.toString()}');
    }
  }

  // DELETE Request
  static Future<dynamic> asyncDelete(String endpoint) async {
    try {
      final uri = _buildUri(endpoint);
      final response = await http.delete(uri, headers: _headers).timeout(timeoutDuration);
      return _processResponse(response);
    } on SocketException {
      throw ApiException(
        'Gagal menghapus data. Periksa koneksi backend.',
      );
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Terjadi kendala jaringan: ${e.toString()}');
    }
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

