// lib/src/app.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'routes/app_router.dart';
import 'shared/theme/app_theme.dart';

class EduQuizApp extends ConsumerWidget {
  const EduQuizApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider); // <- provider exposé dans lib/src/routes/app_router.dart
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'EduQuiz',
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      routerConfig: router,
    );
  }
}