// lib/src/routes/go_router_refresh.dart
import 'dart:async';
import 'package:flutter/foundation.dart';

/// Petit wrapper pour exposer un Stream comme ChangeNotifier pour go_router
/// (utile si votre version de go_router n'exporte pas GoRouterRefreshStream).
class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _sub;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    // broadcast pour permettre multiples écoutes
    _sub = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}