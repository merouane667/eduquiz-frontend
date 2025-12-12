// lib/main.dart
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'src/app.dart'; // ajuste selon ton projet

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await dotenv.load(fileName: '.env');
  } catch (_) {}
  try {
    final useMock = (dotenv.env['USE_MOCK'] ?? 'true').toString().toLowerCase() == 'true';
    if (!useMock) {
      final storage = const FlutterSecureStorage();
      final token = await storage.read(key: 'auth_token');
      if (token != null && token == 'mock_token_123') {
        await storage.delete(key: 'auth_token');
        // ignore: avoid_print
        print('Deleted mock token at startup');
      }
    }
  } catch (e) {
    // ignore
  }
  runApp(const ProviderScope(child: EduQuizApp()));
}