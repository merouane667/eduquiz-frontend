// lib/src/features/quiz/quizzes_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;

import '../../shared/providers.dart';
import '../../shared/theme/app_theme.dart';
import '../auth/auth_service.dart';

// Simple DTO used for optional header fetch
class CategorySimple {
  final int id;
  final String name;
  final String description;

  CategorySimple({
    required this.id,
    required this.name,
    required this.description,
  });
}

class QuizzesPage extends ConsumerStatefulWidget {
  final String categoryId;
  const QuizzesPage({required this.categoryId, super.key});

  @override
  ConsumerState<QuizzesPage> createState() => _QuizzesPageState();
}

class _QuizzesPageState extends ConsumerState<QuizzesPage> {
  static const _baseUrl = 'http://10.0.2.2:8080';

  // Track bookmarked quiz IDs locally for immediate UI feedback
  final Set<int> _bookmarkedQuizIds = {};
  final Set<int> _bookmarkingInProgress = {};

  Future<CategorySimple?> _fetchCategoryById(int id) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/categories/$id');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final jsonBody = json.decode(res.body) as Map<String, dynamic>;
        return CategorySimple(
          id: jsonBody['id'] is int ? jsonBody['id'] as int : int.tryParse(jsonBody['id'].toString()) ?? id,
          name: (jsonBody['name'] ?? '').toString(),
          description: (jsonBody['description'] ?? '').toString(),
        );
      }
    } catch (_) {}
    return null;
  }

  Future<Map<String, dynamic>?> _fetchRatingSummary(int quizId) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/rating');
      final res = await http.get(uri, headers: {'Content-Type': 'application/json'});
      if (res.statusCode == 200) {
        final body = json.decode(res.body) as Map<String, dynamic>;
        return body;
      }
    } catch (_) {}
    return null;
  }

  Future<List<Map<String, dynamic>>> _fetchComments(int quizId, {int page = 0, int size = 20}) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/comments?page=$page&size=$size');
      final res = await http.get(uri, headers: {'Content-Type': 'application/json'});
      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body is Map && body.containsKey('content')) {
          return (body['content'] as List).cast<dynamic>().map((e) => e as Map<String, dynamic>).toList();
        } else if (body is List) {
          return (body as List).cast<dynamic>().map((e) => e as Map<String, dynamic>).toList();
        }
      }
    } catch (_) {}
    return [];
  }

  int? _getCurrentUserId() {
    final userAsync = ref.read(currentUserStreamProvider);
    return userAsync.whenOrNull(
      data: (user) => user?.id,
    );
  }

  Future<void> _toggleBookmark(int quizId) async {
    final userId = _getCurrentUserId();

    if (userId == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Vous devez être connecté pour ajouter aux favoris')),
        );
      }
      return;
    }

    // Prevent multiple taps
    if (_bookmarkingInProgress.contains(quizId)) return;

    setState(() {
      _bookmarkingInProgress.add(quizId);
    });

    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/bookmark');
      final res = await http.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'userId': userId}),
      );

      debugPrint('Bookmark response: ${res.statusCode} - ${res.body}');

      if (res.statusCode == 200 || res.statusCode == 201) {
        setState(() {
          if (_bookmarkedQuizIds.contains(quizId)) {
            _bookmarkedQuizIds.remove(quizId);
          } else {
            _bookmarkedQuizIds.add(quizId);
          }
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                _bookmarkedQuizIds.contains(quizId)
                    ? 'Quiz ajouté aux favoris'
                    : 'Quiz retiré des favoris',
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: ${res.body}')),
          );
        }
      }
    } catch (e) {
      debugPrint('Bookmark error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur réseau: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _bookmarkingInProgress.remove(quizId);
        });
      }
    }
  }

  Future<void> _openCommentsSheet(BuildContext context, int quizId) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) {
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.6,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Row(
                    children: [
                      Text('Commentaires', style: Theme.of(ctx).textTheme.titleMedium),
                      const Spacer(),
                      IconButton(onPressed: () => Navigator.of(ctx).pop(), icon: const Icon(Icons.close))
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: FutureBuilder<List<Map<String, dynamic>>>(
                    future: _fetchComments(quizId),
                    builder: (context, snap) {
                      if (snap.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      final comments = snap.data ?? [];
                      if (comments.isEmpty) {
                        return const Center(child: Text('Aucun commentaire'));
                      }
                      return ListView.separated(
                        padding: const EdgeInsets.all(12),
                        itemBuilder: (c, i) {
                          final cm = comments[i];
                          final content = cm['content']?.toString() ?? '';
                          final odUserId = cm['userId']?.toString() ?? 'anonyme';
                          final createdAt = cm['createdAt']?.toString() ?? '';
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primary.withOpacity(0.1),
                              child: Text(
                                odUserId.isNotEmpty ? odUserId[0].toUpperCase() : 'A',
                                style: TextStyle(color: AppColors.primary),
                              ),
                            ),
                            title: Text(content),
                            subtitle: Text('Utilisateur $odUserId • $createdAt', style: const TextStyle(fontSize: 12)),
                          );
                        },
                        separatorBuilder: (_, __) => const Divider(),
                        itemCount: comments.length,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final catIdInt = int.tryParse(widget.categoryId) ?? 0;
    final quizzesAsync = ref.watch(quizzesByCategoryProvider(catIdInt));
    final userAsync = ref.watch(currentUserStreamProvider);
    final isLoggedIn = userAsync.whenOrNull(data: (user) => user != null) ?? false;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => GoRouter.of(context).go('/app/home'),
          tooltip: 'Back to Home',
        ),
        title: const Text('Quizzes'),
      ),
      backgroundColor: AppColors.background,
      body: quizzesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, st) => Padding(
          padding: const EdgeInsets.all(16),
          child: Center(child: Text('Erreur chargement quizzes: $e')),
        ),
        data: (quizzes) {
          if (quizzes.isEmpty) {
            return const Center(child: Text('Aucun quiz trouvé pour cette catégorie'));
          }

          final headerFuture = _fetchCategoryById(catIdInt);

          return ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: quizzes.length + 1,
            separatorBuilder: (_, __) => const SizedBox(height: 8),
            itemBuilder: (context, idx) {
              if (idx == 0) {
                return FutureBuilder<CategorySimple?>(
                  future: headerFuture,
                  builder: (context, snap) {
                    String categoryName = 'Category $catIdInt';
                    String categoryDescription = '';
                    if (snap.hasData && snap.data != null) {
                      categoryName = snap.data!.name;
                      categoryDescription = snap.data!.description;
                    } else {
                      try {
                        final first = quizzes.first;
                        final cat = first.category;
                        if (cat != null) {
                          categoryName = cat.name ?? categoryName;
                          categoryDescription = cat.description ?? '';
                        }
                      } catch (_) {}
                    }
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(categoryName, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          if (categoryDescription.isNotEmpty)
                            Text(categoryDescription, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
                          const SizedBox(height: 8),
                        ],
                      ),
                    );
                  },
                );
              }

              final quiz = quizzes[idx - 1];
              final titleText = quiz.title ?? 'Titre inconnu';
              final difficulty = quiz.difficulty ?? '';
              final quizCategoryName = quiz.category?.name ?? '';
              final quizId = quiz.id ?? 0;
              final isBookmarked = _bookmarkedQuizIds.contains(quizId);
              final isBookmarking = _bookmarkingInProgress.contains(quizId);

              Widget? difficultyWidget;
              if (difficulty.isNotEmpty) {
                difficultyWidget = Chip(
                  label: Text(difficulty),
                  visualDensity: VisualDensity.compact,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  backgroundColor: colorScheme.surfaceVariant,
                );
              }

              return Card(
                elevation: 1,
                margin: const EdgeInsets.symmetric(vertical: 4),
                child: InkWell(
                  onTap: () {
                    if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                  },
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Title and difficulty row
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                titleText,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (difficultyWidget != null) difficultyWidget,
                          ],
                        ),
                        const SizedBox(height: 4),

                        // Category name
                        if (quizCategoryName.isNotEmpty)
                          Text(
                            quizCategoryName,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.muted,
                            ),
                          ),
                        const SizedBox(height: 8),

                        // Actions row
                        Row(
                          children: [
                            // Rating display
                            FutureBuilder<Map<String, dynamic>?>(
                              future: _fetchRatingSummary(quizId),
                              builder: (context, snap) {
                                if (snap.connectionState == ConnectionState.waiting) {
                                  return const SizedBox(
                                    width: 40,
                                    height: 20,
                                    child: Center(
                                      child: CircularProgressIndicator(strokeWidth: 2),
                                    ),
                                  );
                                }
                                final rating = snap.data;
                                if (rating == null) return const SizedBox.shrink();
                                final avg = rating['average'] ?? rating['avg'] ?? rating['rating'] ?? 0;
                                final count = rating['count'] ?? 0;
                                return Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.star, size: 16, color: Colors.amber),
                                    const SizedBox(width: 4),
                                    Text(
                                      avg != null
                                          ? (double.tryParse(avg.toString())?.toStringAsFixed(1) ?? '$avg')
                                          : '-',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      ' ($count)',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.muted,
                                      ),
                                    ),
                                  ],
                                );
                              },
                            ),
                            const Spacer(),

                            // Bookmark button
                            IconButton(
                              icon: isBookmarking
                                  ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                                  : Icon(
                                isBookmarked ? Icons.bookmark : Icons.bookmark_border,
                                size: 22,
                                color: isBookmarked ? AppColors.primary : null,
                              ),
                              onPressed: (isBookmarking || !isLoggedIn)
                                  ? null
                                  : () => _toggleBookmark(quizId),
                              tooltip: isLoggedIn
                                  ? (isBookmarked ? 'Retirer des favoris' : 'Ajouter aux favoris')
                                  : 'Connectez-vous pour ajouter aux favoris',
                              visualDensity: VisualDensity.compact,
                            ),

                            // Comment button
                            IconButton(
                              icon: const Icon(Icons.comment_outlined, size: 20),
                              onPressed: () => _openCommentsSheet(context, quizId),
                              tooltip: 'Voir les commentaires',
                              visualDensity: VisualDensity.compact,
                            ),

                            // Play button
                            IconButton(
                              icon: const Icon(Icons.play_arrow, size: 24),
                              onPressed: () {
                                if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                              },
                              tooltip: 'Commencer le quiz',
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}