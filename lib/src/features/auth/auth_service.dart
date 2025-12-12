// lib/src/features/auth/auth_service.dart
import 'dart:async';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../../shared/models/user.dart';
import '../../shared/repositories/auth_repository.dart';
// IMPORTANT: Import providers from shared/providers.dart instead of duplicating
import '../../shared/providers.dart';

// REMOVED duplicate apiClientProvider - using the one from shared/providers.dart

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  // Use the shared apiClientProvider
  final client = ref.watch(apiClientProvider);
  return AuthRepository(client: client);
});

class AuthService {
  final FlutterSecureStorage _storage;
  final AuthRepository _repo;
  final bool _useMock;

  final _authController = StreamController<bool>.broadcast();
  final _userController = StreamController<User?>.broadcast();

  bool _signedIn = false;
  User? _currentUser;

  AuthService({
    FlutterSecureStorage? storage,
    required bool useMock,
    required AuthRepository repo,
  })  : _storage = storage ?? const FlutterSecureStorage(),
        _useMock = useMock,
        _repo = repo {
    _init();
  }

  Future<void> _init() async {
    try {
      final token = await _storage.read(key: 'auth_token');
      // ignore: avoid_print
      print('AuthService._init token=$token useMock=$_useMock');

      if (token == null || token.isEmpty) {
        _setUnauthenticated();
        return;
      }

      if (!_useMock && token == 'mock_token_123') {
        await _storage.delete(key: 'auth_token');
        // ignore: avoid_print
        print('Deleted mock token at init because USE_MOCK=false');
        _setUnauthenticated();
        return;
      }

      if (!_useMock) {
        try {
          final user = await _repo.me();
          _setAuthenticated(user);
          // ignore: avoid_print
          print('Token validated via /auth/me user=${user.username} score=${user.scoreTotal}');
          return;
        } catch (e) {
          await _storage.delete(key: 'auth_token');
          // ignore: avoid_print
          print('Invalid token at init: $e');
          _setUnauthenticated();
          return;
        }
      }

      // Mock mode
      final demo = User(
        id: 0,
        username: 'Demo User',
        email: 'demo@local',
        avatarUrl: null,
        scoreTotal: 0,
        level: 'Demo',
      );
      _setAuthenticated(demo);
      // ignore: avoid_print
      print('Using demo user (USE_MOCK=true)');
    } catch (e, st) {
      // ignore: avoid_print
      print('AuthService._init error: $e\n$st');
      _setUnauthenticated();
    }
  }

  void _setAuthenticated(User user) {
    _signedIn = true;
    _currentUser = user;
    _authController.add(true);
    _userController.add(user);
    // ignore: avoid_print
    print('User authenticated: ${user.username}, scoreTotal=${user.scoreTotal}');
  }

  void _setUnauthenticated() {
    _signedIn = false;
    _currentUser = null;
    _authController.add(false);
    _userController.add(null);
  }

  Stream<bool> get authStateChanges => _authController.stream;
  Stream<User?> get userChanges => _userController.stream;

  bool get isSignedInSync => _signedIn;
  User? get currentUser => _currentUser;

  /// Login wrapper: uses AuthRepository.login() which stores token and returns User
  Future<bool> login({required String email, required String password}) async {
    if (!_useMock) {
      try {
        final user = await _repo.login(email, password);
        _setAuthenticated(user);
        // ignore: avoid_print
        print('Login success: ${user.username}, scoreTotal=${user.scoreTotal}');
        return true;
      } catch (e, st) {
        // ignore: avoid_print
        print('Login failed: $e\n$st');
        return false;
      }
    }

    // mock fallback
    await Future.delayed(const Duration(milliseconds: 700));
    final demo = User(
      id: 0,
      username: 'Demo User',
      email: email,
      avatarUrl: null,
      scoreTotal: 0,
      level: 'Demo',
    );
    _setAuthenticated(demo);
    await _storage.write(key: 'auth_token', value: 'mock_token_123');
    return true;
  }

  /// Register wrapper
  Future<bool> register({
    required String username,
    required String email,
    required String password,
  }) async {
    if (!_useMock) {
      try {
        final user = await _repo.register(username, email, password);
        _setAuthenticated(user);
        // ignore: avoid_print
        print('Register success: ${user.username}, scoreTotal=${user.scoreTotal}');
        return true;
      } catch (e, st) {
        // ignore: avoid_print
        print('Register failed: $e\n$st');
        return false;
      }
    }

    await Future.delayed(const Duration(milliseconds: 900));
    final demo = User(
      id: 0,
      username: username,
      email: email,
      avatarUrl: null,
      scoreTotal: 0,
      level: 'Demo',
    );
    _setAuthenticated(demo);
    await _storage.write(key: 'auth_token', value: 'mock_token_123');
    return true;
  }

  /// Refresh current user data from server
  Future<void> refreshUser() async {
    if (!_useMock && _signedIn) {
      try {
        final user = await _repo.me();
        _setAuthenticated(user);
        // ignore: avoid_print
        print('User refreshed: ${user.username}, scoreTotal=${user.scoreTotal}');
      } catch (e) {
        // ignore: avoid_print
        print('Failed to refresh user: $e');
      }
    }
  }

  Future<void> logout() async {
    await _storage.delete(key: 'auth_token');
    _setUnauthenticated();
    // ignore: avoid_print
    print('Logged out');
  }

  void dispose() {
    _authController.close();
    _userController.close();
  }
}

/// Provider creator that constructs AuthService with the repository and safe env read.
final authServiceProvider = Provider<AuthService>((ref) {
  var useMock = true;
  try {
    final v = dotenv.env['USE_MOCK'];
    if (v != null) useMock = v.toLowerCase() == 'true';
  } catch (_) {
    useMock = true;
  }
  final repo = ref.watch(authRepositoryProvider);
  final svc = AuthService(useMock: useMock, repo: repo);
  ref.onDispose(() => svc.dispose());
  return svc;
});

/// StreamProvider for the current User (emits the current snapshot immediately,
/// then forwards subsequent events from AuthService.userChanges)
final currentUserStreamProvider = StreamProvider<User?>((ref) {
  final svc = ref.watch(authServiceProvider);

  Stream<User?> generator() async* {
    // Emit immediate snapshot (may be null)
    yield svc.currentUser;
    // Then forward subsequent updates
    yield* svc.userChanges;
  }

  return generator();
});

/// Synchronous provider to read the current user snapshot
final currentUserProvider = Provider<User?>((ref) {
  final svc = ref.watch(authServiceProvider);
  return svc.currentUser;
});