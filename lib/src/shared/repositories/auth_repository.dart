// lib/src/shared/repositories/auth_repository.dart
import 'dart:convert';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../api/api_client.dart';
import '../models/user.dart';

class AuthRepository {
  final ApiClient client;
  final FlutterSecureStorage storage;

  AuthRepository({required this.client, FlutterSecureStorage? storage})
      : storage = storage ?? const FlutterSecureStorage();

  /// POST /api/auth/login
  /// Expected shapes:
  ///  - { "token": "...", "user": { ... } }
  ///  - { "token": "..." }
  ///  - { "user": { ... } }
  ///  - or token as plain string (unlikely)
  /// Returns a User (will call /auth/me if only token returned).
  Future<User> login(String email, String password) async {
    final body = {'email': email, 'password': password};
    final res = await client.post('/api/auth/login', body: body);

    // If response is a Map (JSON object)
    if (res is Map<String, dynamic>) {
      // store token if provided
      final token = (res['token'] ?? res['accessToken'] ?? res['access_token'])?.toString();
      if (token != null && token.isNotEmpty) {
        await storage.write(key: 'auth_token', value: token);
      }

      // if user object provided, return it
      if (res['user'] is Map) {
        return User.fromJson(Map<String, dynamic>.from(res['user']));
      }

      // maybe the whole res is the user
      try {
        return User.fromJson(Map<String, dynamic>.from(res));
      } catch (_) {}
    }

    // If res is string (token) store and call /me
    if (res is String) {
      await storage.write(key: 'auth_token', value: res);
      return await me();
    }

    // fallback: try /me (will throw if unauthorized)
    return await me();
  }

  /// POST /api/auth/register
  Future<User> register(String username, String email, String password) async {
    final body = {'username': username, 'email': email, 'password': password};
    final res = await client.post('/api/auth/register', body: body);

    if (res is Map<String, dynamic>) {
      final token = (res['token'] ?? res['accessToken'] ?? res['access_token'])?.toString();
      if (token != null && token.isNotEmpty) {
        await storage.write(key: 'auth_token', value: token);
      }
      if (res['user'] is Map) {
        return User.fromJson(Map<String, dynamic>.from(res['user']));
      }
      try {
        return User.fromJson(Map<String, dynamic>.from(res));
      } catch (_) {}
    }

    return await me();
  }

  /// GET /api/auth/me
  Future<User> me() async {
    final res = await client.get('/api/auth/me');
    if (res is Map<String, dynamic>) return User.fromJson(Map<String, dynamic>.from(res));
    throw ApiException('Invalid /auth/me response');
  }

  Future<void> logout() async {
    await storage.delete(key: 'auth_token');
  }
}