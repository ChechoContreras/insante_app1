// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../utils/constants.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final _storage = const FlutterSecureStorage();

  // ── Headers ───────────────────────────────────────────
  Future<Map<String, String>> _headers({bool auth = true}) async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (auth) {
      final token = await _storage.read(key: AppConstants.prefToken);
      if (token != null) headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Uri _uri(String endpoint, [Map<String, String>? params]) {
    final uri = Uri.parse('${AppConstants.baseUrl}$endpoint');
    if (params != null && params.isNotEmpty) {
      return uri.replace(queryParameters: params);
    }
    return uri;
  }

  // ── GET ───────────────────────────────────────────────
  Future<Map<String, dynamic>> get(
    String endpoint, {
    Map<String, String>? queryParams,
  }) async {
    final response = await http.get(
      _uri(endpoint, queryParams),
      headers: await _headers(),
    );
    return _handle(response);
  }

  // ── POST ──────────────────────────────────────────────
  Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic> body, {
    bool auth = true,
  }) async {
    final response = await http.post(
      _uri(endpoint),
      headers: await _headers(auth: auth),
      body: jsonEncode(body),
    );
    return _handle(response);
  }

  // ── PUT ───────────────────────────────────────────────
  Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.put(
      _uri(endpoint),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handle(response);
  }

  // ── PATCH ─────────────────────────────────────────────
  Future<Map<String, dynamic>> patch(
    String endpoint,
    Map<String, dynamic> body,
  ) async {
    final response = await http.patch(
      _uri(endpoint),
      headers: await _headers(),
      body: jsonEncode(body),
    );
    return _handle(response);
  }

  // ── DELETE ────────────────────────────────────────────
  Future<Map<String, dynamic>> delete(String endpoint) async {
    final response = await http.delete(
      _uri(endpoint),
      headers: await _headers(),
    );
    return _handle(response);
  }

  // ── Multipart (adjuntos) ──────────────────────────────
  Future<Map<String, dynamic>> postMultipart(
    String endpoint,
    Map<String, String> fields, {
    String? filePath,
    String fieldName = 'archivo',
  }) async {
    final token = await _storage.read(key: AppConstants.prefToken);
    final request = http.MultipartRequest('POST', _uri(endpoint));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    }
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handle(response);
  }

  // ── PUT Multipart (foto de perfil) ──────────────────
  Future<Map<String, dynamic>> putMultipart(
    String endpoint, {
    String? filePath,
    String fieldName = 'foto_perfil',
    Map<String, String> fields = const {},
  }) async {
    final token = await _storage.read(key: AppConstants.prefToken);
    final request = http.MultipartRequest('PUT', _uri(endpoint));
    if (token != null) request.headers['Authorization'] = 'Bearer $token';
    request.fields.addAll(fields);
    if (filePath != null) {
      request.files.add(await http.MultipartFile.fromPath(fieldName, filePath));
    }
    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);
    return _handle(response);
  }

  // ── Handler ───────────────────────────────────────────
  Map<String, dynamic> _handle(http.Response response) {
    final body = jsonDecode(utf8.decode(response.bodyBytes));
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return body as Map<String, dynamic>;
    }
    final msg = (body as Map<String, dynamic>)['message'] ?? 'Error desconocido';
    throw ApiException(message: msg.toString(), statusCode: response.statusCode);
  }

  // ── Token storage ─────────────────────────────────────
  Future<void> saveTokens(String access, String refresh) async {
    await _storage.write(key: AppConstants.prefToken, value: access);
    await _storage.write(key: AppConstants.prefRefreshToken, value: refresh);
  }

  Future<void> clearTokens() async {
    await _storage.deleteAll();
  }

  Future<String?> get accessToken =>
      _storage.read(key: AppConstants.prefToken);
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException({required this.message, required this.statusCode});

  @override
  String toString() => 'ApiException($statusCode): $message';
}