// lib/src/shared/repositories/api_config.dart
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'api_client.dart';

String _safeEnv(String key, {String? fallback}) {
  try {
    // Access dotenv.env may throw NotInitializedError if dotenv.load wasn't called yet.
    final v = dotenv.env[key];
    if (v == null || v.isEmpty) return fallback ?? '';
    return v;
  } catch (_) {
    // If dotenv isn't initialized (or any other error), return the fallback.
    return fallback ?? '';
  }
}

final apiClientProvider = Provider<ApiClient>((ref) {
  // Use safe reads with sensible defaults
  final baseUrl = _safeEnv('API_BASE_URL', fallback: 'https://yourapi.example.com');
  final useMockStr = _safeEnv('USE_MOCK', fallback: 'true').toLowerCase();
  final useMock = useMockStr == 'true' || useMockStr == '1';

  // Use a single shared FlutterSecureStorage instance
  final storage = const FlutterSecureStorage();
  return ApiClient(baseUrl: baseUrl, storage: storage, useMock: useMock);
});