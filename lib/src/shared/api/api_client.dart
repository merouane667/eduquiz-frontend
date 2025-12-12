// lib/src/shared/api/api_client.dart
import 'dart:convert';
import 'dart:io' show Platform;
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, [this.statusCode]);
  @override
  String toString() => 'ApiException($statusCode)';
}

class ApiClient {
  final String baseUrl;
  final http.Client httpClient;
  final FlutterSecureStorage storage;

  ApiClient({
    required this.baseUrl,
    http.Client? httpClient,
    FlutterSecureStorage? storage,
  })  : httpClient = httpClient ?? http.Client(),
        storage = storage ?? const FlutterSecureStorage();

  Future<Map<String, String>> _defaultHeaders() async {
    final headers = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    try {
      final token = await storage.read(key: 'auth_token');
      // DEBUG LOGS
      print('=== _defaultHeaders DEBUG ===');
      print('Token is null: ${token == null}');
      print('Token is empty: ${token?.isEmpty ?? true}');
      if (token != null && token.isNotEmpty) {
        print('Token found! Length: ${token.length}');
        print('Token (first 40 chars): ${token.substring(0, token.length > 40 ? 40 : token.length)}...');
        headers['Authorization'] = 'Bearer $token';
      } else {
        print('WARNING: No token found in secure storage!');
      }
      print('Final headers keys: ${headers.keys.toList()}');
      print('=============================');
    } catch (e) {
      print('ERROR reading token from storage: $e');
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final normalized = path.startsWith('/') ? path : '/$path';
    final u = Uri.parse(baseUrl + normalized);
    if (query == null || query.isEmpty) return u;
    return u.replace(queryParameters: query.map((k, v) => MapEntry(k, v.toString())));
  }

  Future<dynamic> get(String path, {Map<String, dynamic>? query}) async {
    final uri = _uri(path, query);
    // ignore: avoid_print
    print('HTTP GET -> $uri');
    final headers = await _defaultHeaders();
    print('Request headers: $headers');
    final res = await httpClient.get(uri, headers: headers);
    print('Response status: ${res.statusCode}');
    return _processResponse(res);
  }

  Future<dynamic> post(String path, {Object? body, Map<String, dynamic>? query}) async {
    final uri = _uri(path, query);
    // ignore: avoid_print
    print('HTTP POST -> $uri body=${body != null ? body.toString() : null}');
    final headers = await _defaultHeaders();
    print('Request headers: $headers');
    final res = await httpClient.post(uri, headers: headers, body: body == null ? null : jsonEncode(body));
    print('Response status: ${res.statusCode}');
    return _processResponse(res);
  }

  Future<dynamic> put(String path, {Object? body, Map<String, dynamic>? query}) async {
    final uri = _uri(path, query);
    // ignore: avoid_print
    print('HTTP PUT -> $uri body=${body != null ? body.toString() : null}');
    final headers = await _defaultHeaders();
    final res = await httpClient.put(uri, headers: headers, body: body == null ? null : jsonEncode(body));
    return _processResponse(res);
  }

  Future<dynamic> delete(String path, {Map<String, dynamic>? query}) async {
    final uri = _uri(path, query);
    // ignore: avoid_print
    print('HTTP DELETE -> $uri');
    final headers = await _defaultHeaders();
    final res = await httpClient.delete(uri, headers: headers);
    return _processResponse(res);
  }

  dynamic _processResponse(http.Response res) {
    final code = res.statusCode;
    print('Processing response: statusCode=$code');
    if (code >= 200 && code < 300) {
      if (res.body.isEmpty) return null;
      try {
        return jsonDecode(res.body);
      } catch (_) {
        return res.body;
      }
    } else {
      String msg = res.body;
      try {
        final json = jsonDecode(res.body);
        if (json is Map && json['message'] != null) msg = json['message'].toString();
      } catch (_) {}
      print('API Error: $code - $msg');
      throw ApiException(msg, code);
    }
  }

  /// Safe factory: read API_BASE_URL from dotenv if present, fallback to localhost,
  /// and automatically map localhost/127.0.0.1 to 10.0.2.2 when running on Android emulator.
  static ApiClient fromEnv({http.Client? client, FlutterSecureStorage? storage}) {
    String base = 'http://10.0.2.2:8080';
    try {
      final envBase = dotenv.env['API_BASE_URL'];
      if (envBase != null && envBase.isNotEmpty) base = envBase;
    } catch (_) {
      // dotenv not initialized -> keep default
    }

    // If running on Android replace localhost/127.0.0.1 with emulator host
    try {
      if (Platform.isAndroid) {
        if (base.contains('localhost')) base = base.replaceAll('localhost', '10.0.2.2');
        if (base.contains('127.0.0.1')) base = base.replaceAll('127.0.0.1', '10.0.2.2');
      }
    } catch (_) {
      // Platform check failed -> ignore
    }

    print('ApiClient created with baseUrl: $base');
    return ApiClient(baseUrl: base, httpClient: client, storage: storage);
  }
}