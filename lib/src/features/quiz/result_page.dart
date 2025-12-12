// lib/src/features/quiz/result_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_theme.dart';
import '../auth/auth_service.dart';

class ResultPage extends ConsumerStatefulWidget {
  final dynamic resultData;

  const ResultPage({
    this.resultData,
    super.key,
  });

  @override
  ConsumerState<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends ConsumerState<ResultPage> {
  static const _baseUrl = 'http://10.0.2.2:8080';

  int? _selectedRating;
  bool _ratingLoading = false;
  final TextEditingController _commentController = TextEditingController();
  bool _commentLoading = false;

  int? _extractQuizId() {
    try {
      final d = widget.resultData;
      debugPrint('ResultData type: ${d.runtimeType}');
      debugPrint('ResultData: $d');

      if (d == null) return null;

      if (d is Map) {
        final val = d['quizId'] ?? d['quiz']?['id'] ?? d['id'];
        debugPrint('Extracted quizId from Map: $val');
        return val != null ? int.tryParse(val.toString()) : null;
      } else {
        try {
          final dynamic val = d.quizId ?? d.quiz?.id ?? d.id;
          debugPrint('Extracted quizId from Object: $val');
          return val != null ? int.tryParse(val.toString()) : null;
        } catch (e) {
          debugPrint('Error extracting quizId from object: $e');
          return null;
        }
      }
    } catch (e) {
      debugPrint('Error in _extractQuizId: $e');
      return null;
    }
  }

  int? _getCurrentUserId() {
    final userAsync = ref.read(currentUserStreamProvider);
    return userAsync.whenOrNull(
      data: (user) => user?.id,
    );
  }

  Future<void> _postRating(int value) async {
    final quizId = _extractQuizId();
    final userId = _getCurrentUserId();

    debugPrint('Posting rating: quizId=$quizId, value=$value, userId=$userId');

    if (quizId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de déterminer l\'ID du quiz')),
      );
      return;
    }

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous devez être connecté pour noter')),
      );
      return;
    }

    setState(() => _ratingLoading = true);

    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/rating');
      debugPrint('Rating URI: $uri');

      final body = json.encode({
        'userId': userId,
        'value': value,
      });
      debugPrint('Rating body: $body');

      final res = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      debugPrint('Rating response: ${res.statusCode} - ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        setState(() => _selectedRating = value);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Merci pour votre évaluation')),
          );
        }
      } else {
        final msg = res.body.isNotEmpty ? res.body : 'HTTP ${res.statusCode}';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $msg')),
          );
        }
      }
    } catch (e) {
      debugPrint('Rating error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _ratingLoading = false);
      }
    }
  }

  Future<void> _postComment() async {
    final quizId = _extractQuizId();
    final content = _commentController.text.trim();
    final userId = _getCurrentUserId();

    debugPrint('Posting comment: quizId=$quizId, content=$content, userId=$userId');

    if (quizId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Impossible de déterminer l\'ID du quiz')),
      );
      return;
    }

    if (userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Vous devez être connecté pour commenter')),
      );
      return;
    }

    if (content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le commentaire est vide')),
      );
      return;
    }

    if (content.length > 1000) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Le commentaire est trop long (max 1000 caractères)')),
      );
      return;
    }

    setState(() => _commentLoading = true);

    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/comments');
      debugPrint('Comment URI: $uri');

      final body = json.encode({
        'userId': userId,
        'content': content,
      });
      debugPrint('Comment body: $body');

      final res = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: body,
      );

      debugPrint('Comment response: ${res.statusCode} - ${res.body}');

      if (res.statusCode == 201 || res.statusCode == 200) {
        _commentController.clear();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Commentaire envoyé')),
          );
        }
      } else {
        final msg = res.body.isNotEmpty ? res.body : 'HTTP ${res.statusCode}';
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $msg')),
          );
        }
      }
    } catch (e) {
      debugPrint('Comment error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _commentLoading = false);
      }
    }
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final extractedQuizId = _extractQuizId();
    final userAsync = ref.watch(currentUserStreamProvider);
    final currentUserId = userAsync.whenOrNull(data: (user) => user?.id);

    debugPrint('BUILD - Extracted quizId: $extractedQuizId, currentUserId: $currentUserId');

    String title = 'Résultat du quiz';
    int? score;
    int? total;

    final d = widget.resultData;
    try {
      if (d != null && d is Map) {
        final sVal = d['score'] ?? d['correct'] ?? d['points'];
        final tVal = d['total'] ?? d['maxScore'] ?? d['totalQuestions'];
        score = sVal != null ? int.tryParse(sVal.toString()) : null;
        total = tVal != null ? int.tryParse(tVal.toString()) : null;
      } else if (d != null) {
        try {
          final dynamic s = d.score ?? d.correct;
          final dynamic t = d.total ?? d.totalQuestions;
          score = s != null ? int.tryParse(s.toString()) : null;
          total = t != null ? int.tryParse(t.toString()) : null;
        } catch (_) {}
      }
    } catch (_) {}

    final theme = Theme.of(context);
    final totalForDisplay = total ?? 5;
    final isLoggedIn = currentUserId != null;

    return Scaffold(
      appBar: AppBar(title: const Text('Résultat')),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 20),

                  if (extractedQuizId != null)
                    Text('Quiz ID: $extractedQuizId', style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey))
                  else
                    Text('⚠️ Quiz ID non trouvé', style: theme.textTheme.bodySmall?.copyWith(color: Colors.red)),

                  const SizedBox(height: 12),

                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Container(
                            width: 88,
                            height: 88,
                            decoration: BoxDecoration(
                              color: AppColors.primary.withOpacity(0.12),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Center(
                              child: Text(
                                score != null ? '$score' : '-',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${score ?? 0} bonnes réponses sur $totalForDisplay',
                                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                                ),
                                const SizedBox(height: 8),
                                if (total != null)
                                  Text(
                                    'Vous avez obtenu ${((score ?? 0) / totalForDisplay * 100).round()}% (${score ?? 0}/$totalForDisplay)',
                                    style: theme.textTheme.bodyMedium?.copyWith(color: AppColors.primary),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: 200,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () => GoRouter.of(context).go('/app/home'),
                          child: const Text('Retour à l\'accueil'),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Message si non connecté
                  if (!isLoggedIn)
                    Card(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      color: Colors.orange.shade50,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(Icons.info_outline, color: Colors.orange.shade700),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Connectez-vous pour noter et commenter ce quiz',
                                style: TextStyle(color: Colors.orange.shade700),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                  if (!isLoggedIn) const SizedBox(height: 16),

                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Notez ce quiz', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          Row(
                            children: List.generate(5, (i) {
                              final val = i + 1;
                              final selected = _selectedRating != null && _selectedRating! >= val;
                              return IconButton(
                                onPressed: (_ratingLoading || extractedQuizId == null || !isLoggedIn)
                                    ? null
                                    : () => _postRating(val),
                                icon: Icon(
                                  selected ? Icons.star : Icons.star_border,
                                  color: selected ? AppColors.primary : AppColors.muted,
                                ),
                              );
                            }),
                          ),
                          if (_ratingLoading) const Padding(
                            padding: EdgeInsets.only(top: 8),
                            child: LinearProgressIndicator(),
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Ajouter un commentaire', style: theme.textTheme.titleMedium),
                          const SizedBox(height: 8),
                          TextField(
                            controller: _commentController,
                            maxLines: 3,
                            enabled: isLoggedIn,
                            decoration: InputDecoration(
                              hintText: isLoggedIn ? 'Votre commentaire...' : 'Connectez-vous pour commenter',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: (_commentLoading || extractedQuizId == null || !isLoggedIn)
                                      ? null
                                      : _postComment,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.primary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: _commentLoading
                                      ? const SizedBox(height: 16, width: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                                      : const Text('Envoyer'),
                                ),
                              ),
                              const SizedBox(width: 8),
                              if (extractedQuizId != null)
                                TextButton(
                                  onPressed: () {
                                    GoRouter.of(context).go('/quiz/$extractedQuizId');
                                  },
                                  child: const Text('Voir le quiz'),
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}