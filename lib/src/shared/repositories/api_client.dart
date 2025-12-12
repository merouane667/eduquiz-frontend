// lib/src/shared/repositories/api_client.dart
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// ApiClient with optional mock mode.
class ApiClient {
  late final Dio dio;
  final FlutterSecureStorage _storage;
  final bool useMock;

  ApiClient({
    required String baseUrl,
    FlutterSecureStorage? storage,
    bool? useMock,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        useMock = useMock ?? false {
    dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(milliseconds: 15000),
      receiveTimeout: const Duration(milliseconds: 15000),
    ));

    dio.interceptors.add(InterceptorsWrapper(onRequest: (options, handler) async {
      final token = await _storage.read(key: 'auth_token');
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
      return handler.next(options);
    }));
  }

  Response _mockResponse(dynamic data, {int statusCode = 200, String path = ''}) {
    return Response(
      requestOptions: RequestOptions(path: path),
      data: data,
      statusCode: statusCode,
    );
  }

  Future<Response> get(String path, {Map<String, dynamic>? queryParameters}) async {
    if (useMock) {
      // keep your existing mocks here or return empty default
      if (path == '/api/auth/me') {
        return _mockResponse({
          'id': 1,
          'email': 'demo@eduquiz.app',
          'name': 'Demo User',
          'points': 1500,
          'level': 5
        }, path: path);
      }
      // default mock
      return _mockResponse([], path: path);
    }
    return dio.get(path, queryParameters: queryParameters);
  }

  Future<Response> post(String path, {dynamic data, Map<String, dynamic>? queryParameters}) async {
    if (useMock) {
      if (path == '/api/auth/login' || path == '/api/auth/register') {
        return _mockResponse({'token': 'mock_token_123'}, path: path);
      }
      if (path.endsWith('/play')) {
        return _mockResponse({'id': 999, 'points': 150, 'percent': 75.0, 'badge': 'Beginner'}, path: path);
      }
      return _mockResponse({'ok': true, 'data': data}, path: path);
    }
    return dio.post(path, data: data, queryParameters: queryParameters);
  }

  Future<Response> put(String path, {dynamic data}) async {
    if (useMock) return _mockResponse({'ok': true}, path: path);
    return dio.put(path, data: data);
  }

  Future<Response> delete(String path) async {
    if (useMock) return _mockResponse({'ok': true}, path: path);
    return dio.delete(path);
  }
}