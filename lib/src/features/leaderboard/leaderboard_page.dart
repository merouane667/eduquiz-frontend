// lib/src/features/leaderboard/leaderboard_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../../shared/theme/app_theme.dart';
import '../../shared/ui/card_rounded.dart';

class CategoryItem {
  final int id;
  final String name;
  final String description;

  CategoryItem({
    required this.id,
    required this.name,
    required this.description,
  });

  factory CategoryItem.fromJson(Map<String, dynamic> json) {
    return CategoryItem(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: (json['name'] ?? '').toString(),
      description: (json['description'] ?? '').toString(),
    );
  }
}

class QuizItem {
  final int id;
  final String title;
  final String difficulty;
  final int? categoryId;
  final String? categoryName;

  QuizItem({
    required this.id,
    required this.title,
    required this.difficulty,
    this.categoryId,
    this.categoryName,
  });

  factory QuizItem.fromJson(Map<String, dynamic> json) {
    int? categoryId;
    String? categoryName;
    if (json['category'] is Map) {
      final cat = json['category'] as Map;
      categoryId = cat['id'] is int ? cat['id'] as int : int.tryParse(cat['id']?.toString() ?? '');
      categoryName = cat['name']?.toString();
    }

    return QuizItem(
      id: json['id'] is int ? json['id'] as int : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      title: (json['title'] ?? '').toString(),
      difficulty: (json['difficulty'] ?? '').toString(),
      categoryId: categoryId,
      categoryName: categoryName,
    );
  }
}

class TopScoreEntry {
  final int id;
  final String username;
  final String? avatarUrl;
  final int score;
  final int? maxScore;
  final double? percentage;
  final DateTime? createdAt;

  // Extra fields to make the UI clearer
  final String? quizTitle;
  final String? quizDifficulty;
  final int? userTotalScore; // user's cumulative scoreTotal from the returned user object

  // New: preview data extracted from quiz.questions (if present)
  final int? quizQuestionsCount;
  final List<String>? quizPreviewQuestions;

  // Category info from quiz
  final int? categoryId;
  final String? categoryName;

  TopScoreEntry({
    required this.id,
    required this.username,
    this.avatarUrl,
    required this.score,
    this.maxScore,
    this.percentage,
    this.createdAt,
    this.quizTitle,
    this.quizDifficulty,
    this.userTotalScore,
    this.quizQuestionsCount,
    this.quizPreviewQuestions,
    this.categoryId,
    this.categoryName,
  });

  factory TopScoreEntry.fromJson(Map<String, dynamic> json) {
    final user = json['user'];
    final quiz = json['quiz'];
    final createdAt = json['createdAt'] != null
        ? DateTime.tryParse(json['createdAt'].toString())
        : null;

    int? parseIntDynamic(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v.toString());
    }

    double? parseDoubleDynamic(dynamic v) {
      if (v == null) return null;
      if (v is double) return v;
      if (v is int) return v.toDouble();
      return double.tryParse(v.toString());
    }

    // Extract a short preview of questions if available
    List<String>? previewQuestions;
    int? questionsCount;
    try {
      if (quiz is Map && quiz['questions'] is List) {
        final qList = (quiz['questions'] as List).cast<dynamic>();
        questionsCount = qList.length;
        previewQuestions = qList
            .take(3)
            .map((q) {
          if (q is Map && q['text'] != null) return q['text'].toString();
          return q?.toString() ?? '';
        })
            .where((s) => s.isNotEmpty)
            .toList();
      }
    } catch (_) {
      previewQuestions = null;
      questionsCount = null;
    }

    // Extract category info from quiz
    int? categoryId;
    String? categoryName;
    try {
      if (quiz is Map && quiz['category'] is Map) {
        final cat = quiz['category'] as Map;
        categoryId = parseIntDynamic(cat['id']);
        categoryName = cat['name']?.toString();
      }
    } catch (_) {}

    return TopScoreEntry(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      username: (user is Map && user['username'] != null)
          ? user['username'].toString()
          : 'Inconnu',
      avatarUrl: (user is Map && user['avatarUrl'] != null)
          ? user['avatarUrl']?.toString()
          : null,
      score: json['score'] is int
          ? json['score'] as int
          : int.tryParse(json['score']?.toString() ?? '0') ?? 0,
      maxScore: parseIntDynamic(json['maxScore']),
      percentage: parseDoubleDynamic(json['percentage']),
      createdAt: createdAt,
      quizTitle: (quiz is Map && quiz['title'] != null) ? quiz['title'].toString() : null,
      quizDifficulty: (quiz is Map && quiz['difficulty'] != null) ? quiz['difficulty'].toString() : null,
      userTotalScore: (user is Map) ? parseIntDynamic(user['scoreTotal']) : null,
      quizQuestionsCount: questionsCount,
      quizPreviewQuestions: previewQuestions,
      categoryId: categoryId,
      categoryName: categoryName,
    );
  }
}

class LeaderboardPage extends StatefulWidget {
  final int? quizId;
  const LeaderboardPage({super.key, this.quizId});

  @override
  State<LeaderboardPage> createState() => _LeaderboardPageState();
}

class _LeaderboardPageState extends State<LeaderboardPage> {
  late Future<List<TopScoreEntry>> _futureTopScores;
  late Future<List<CategoryItem>> _futureCategories;
  late Future<List<QuizItem>> _futureQuizzes;

  // Replace with your machine IP when testing on a real device.
  static const _baseUrl = 'http://10.0.2.2:8080';

  // All quizzes fetched from API
  List<QuizItem> _allQuizzes = [];

  // Filtered quizzes based on selected category
  List<QuizItem> _filteredQuizzes = [];

  // currently selected quiz
  QuizItem? _selectedQuiz;

  // Category filter
  List<CategoryItem> _categories = [];
  int? _selectedCategoryId; // null means "All categories"

  @override
  void initState() {
    super.initState();
    _futureCategories = _fetchCategories();
    _futureQuizzes = _fetchQuizzes();
  }

  Future<List<CategoryItem>> _fetchCategories() async {
    try {
      final uri = Uri.parse('$_baseUrl/api/categories');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final List<dynamic> body = json.decode(res.body) as List<dynamic>;
        final categories = body
            .map((e) => CategoryItem.fromJson(e as Map<String, dynamic>))
            .toList();
        setState(() {
          _categories = categories;
        });
        return categories;
      }
    } catch (e) {
      debugPrint('Error fetching categories: $e');
    }
    return [];
  }

  Future<List<QuizItem>> _fetchQuizzes() async {
    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes');
      final res = await http.get(uri);
      if (res.statusCode == 200) {
        final List<dynamic> body = json.decode(res.body) as List<dynamic>;
        final quizzes = body
            .map((e) => QuizItem.fromJson(e as Map<String, dynamic>))
            .toList();

        setState(() {
          _allQuizzes = quizzes;
          _filteredQuizzes = quizzes;
          // Set initial selected quiz
          if (widget.quizId != null) {
            _selectedQuiz = quizzes.firstWhere(
                  (q) => q.id == widget.quizId,
              orElse: () => quizzes.first,
            );
          } else if (quizzes.isNotEmpty) {
            _selectedQuiz = quizzes.first;
          }
          // Load top scores for selected quiz
          if (_selectedQuiz != null) {
            _futureTopScores = _fetchTopScores(_selectedQuiz!.id);
          }
        });
        return quizzes;
      }
    } catch (e) {
      debugPrint('Error fetching quizzes: $e');
    }
    return [];
  }

  Future<List<TopScoreEntry>> _fetchTopScores(int quizId) async {
    final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/top-scores');
    final res = await http.get(uri);
    if (res.statusCode == 200) {
      final List<dynamic> body = json.decode(res.body) as List<dynamic>;
      return body
          .map((e) => TopScoreEntry.fromJson(e as Map<String, dynamic>))
          .toList();
    }
    throw Exception('HTTP ${res.statusCode}: ${res.body}');
  }

  void _refresh() {
    setState(() {
      _futureCategories = _fetchCategories();
      _futureQuizzes = _fetchQuizzes();
    });
  }

  void _onQuizChanged(QuizItem? quiz) {
    if (quiz == null) return;
    setState(() {
      _selectedQuiz = quiz;
      _futureTopScores = _fetchTopScores(quiz.id);
    });
  }

  void _onNext() {
    if (_filteredQuizzes.isEmpty || _selectedQuiz == null) return;
    final idx = _filteredQuizzes.indexWhere((q) => q.id == _selectedQuiz!.id);
    if (idx < 0) return;
    final nextIdx = (idx + 1) % _filteredQuizzes.length;
    _onQuizChanged(_filteredQuizzes[nextIdx]);
  }

  void _onPrev() {
    if (_filteredQuizzes.isEmpty || _selectedQuiz == null) return;
    final idx = _filteredQuizzes.indexWhere((q) => q.id == _selectedQuiz!.id);
    if (idx < 0) return;
    final prevIdx = (idx - 1 + _filteredQuizzes.length) % _filteredQuizzes.length;
    _onQuizChanged(_filteredQuizzes[prevIdx]);
  }

  void _onCategoryChanged(int? categoryId) {
    setState(() {
      _selectedCategoryId = categoryId;

      // Filter quizzes by category
      if (categoryId == null) {
        _filteredQuizzes = _allQuizzes;
      } else {
        _filteredQuizzes = _allQuizzes.where((q) => q.categoryId == categoryId).toList();
      }

      // Reset selected quiz to first in filtered list
      if (_filteredQuizzes.isNotEmpty) {
        _selectedQuiz = _filteredQuizzes.first;
        _futureTopScores = _fetchTopScores(_selectedQuiz!.id);
      } else {
        _selectedQuiz = null;
      }
    });
  }

  Future<void> _showPreviewDialog(BuildContext context, TopScoreEntry entry) async {
    final title = entry.quizTitle ?? 'Quiz';
    final difficulty = entry.quizDifficulty ?? 'Inconnu';
    final questionsCount = entry.quizQuestionsCount ?? 0;
    final preview = entry.quizPreviewQuestions ?? [];

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Expanded(child: Text('Aperçu — $title')),
            Chip(label: Text(difficulty), backgroundColor: AppColors.primary.withOpacity(0.12)),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Questions: $questionsCount', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (preview.isEmpty)
                const Text('Aucun aperçu disponible.')
              else
                ...preview.map((q) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text('• $q'),
                )),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Fermer')),
        ],
      ),
    );
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return Colors.green;
      case 'medium':
        return Colors.orange;
      case 'hard':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Replace with real current username from auth provider if available
    const currentUsername = 'merouane';

    final surfaceColor = Theme.of(context).colorScheme.surface;
    final primaryColor = AppColors.primary;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Classement'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _refresh,
            tooltip: 'Actualiser',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: CardRounded(
            child: FutureBuilder<List<QuizItem>>(
              future: _futureQuizzes,
              builder: (context, quizSnap) {
                if (quizSnap.connectionState == ConnectionState.waiting && _allQuizzes.isEmpty) {
                  return const Center(child: CircularProgressIndicator());
                }

                return Column(
                  children: [
                    // Category filter dropdown
                    FutureBuilder<List<CategoryItem>>(
                      future: _futureCategories,
                      builder: (context, snap) {
                        final categories = snap.data ?? _categories;
                        return Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          child: Row(
                            children: [
                              const Icon(Icons.filter_list, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Catégorie:',
                                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.muted.withOpacity(0.3)),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<int?>(
                                      value: _selectedCategoryId,
                                      isExpanded: true,
                                      hint: const Text('Toutes les catégories'),
                                      items: [
                                        const DropdownMenuItem<int?>(
                                          value: null,
                                          child: Text('Toutes les catégories'),
                                        ),
                                        ...categories.map((cat) => DropdownMenuItem<int?>(
                                          value: cat.id,
                                          child: Text(cat.name),
                                        )),
                                      ],
                                      onChanged: _onCategoryChanged,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),

                    // Quiz selector with prev/next buttons
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.chevron_left),
                            tooltip: 'Quiz précédent',
                            onPressed: _filteredQuizzes.length > 1 ? _onPrev : null,
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.muted.withOpacity(0.3)),
                              ),
                              child: DropdownButtonHideUnderline(
                                child: DropdownButton<int>(
                                  value: _selectedQuiz?.id,
                                  isExpanded: true,
                                  hint: const Text('Sélectionner un quiz'),
                                  items: _filteredQuizzes.map((quiz) => DropdownMenuItem<int>(
                                    value: quiz.id,
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            quiz.title,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                          decoration: BoxDecoration(
                                            color: _getDifficultyColor(quiz.difficulty).withOpacity(0.15),
                                            borderRadius: BorderRadius.circular(4),
                                          ),
                                          child: Text(
                                            quiz.difficulty,
                                            style: TextStyle(
                                              fontSize: 10,
                                              color: _getDifficultyColor(quiz.difficulty),
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )).toList(),
                                  onChanged: (id) {
                                    if (id == null) return;
                                    final quiz = _filteredQuizzes.firstWhere((q) => q.id == id);
                                    _onQuizChanged(quiz);
                                  },
                                ),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.chevron_right),
                            tooltip: 'Quiz suivant',
                            onPressed: _filteredQuizzes.length > 1 ? _onNext : null,
                          ),
                        ],
                      ),
                    ),

                    // Quiz info header
                    if (_selectedQuiz != null)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        child: Row(
                          children: [
                            if (_selectedQuiz!.categoryName != null)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: primaryColor.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  _selectedQuiz!.categoryName!,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: primaryColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            const Spacer(),
                            Text(
                              '${_filteredQuizzes.indexWhere((q) => q.id == _selectedQuiz!.id) + 1} / ${_filteredQuizzes.length} quiz',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),

                    const Divider(height: 1),

                    // Leaderboard content
                    Expanded(
                      child: _selectedQuiz == null
                          ? const Center(child: Text('Aucun quiz disponible pour cette catégorie'))
                          : FutureBuilder<List<TopScoreEntry>>(
                        future: _futureTopScores,
                        builder: (context, snap) {
                          if (snap.connectionState == ConnectionState.waiting) {
                            return const Center(child: CircularProgressIndicator());
                          }
                          if (snap.hasError) {
                            return Center(
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text('Échec du chargement: ${snap.error}'),
                                    const SizedBox(height: 12),
                                    ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          _futureTopScores = _fetchTopScores(_selectedQuiz!.id);
                                        });
                                      },
                                      child: const Text('Réessayer'),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }

                          final allItems = snap.data ?? [];

                          if (allItems.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.leaderboard_outlined, size: 64, color: AppColors.muted.withOpacity(0.5)),
                                  const SizedBox(height: 16),
                                  const Text('Aucun score pour ce quiz.'),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Soyez le premier à jouer !',
                                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }

                          // Filter to only show scores >= 4
                          final items = allItems.where((e) => e.score >= 4).toList();

                          if (items.isEmpty) {
                            return Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.emoji_events_outlined, size: 64, color: AppColors.muted.withOpacity(0.5)),
                                  const SizedBox(height: 16),
                                  const Text('Aucun score ≥ 4 pour ce quiz.'),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Essayez d\'obtenir un meilleur score !',
                                    style: TextStyle(color: AppColors.muted, fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }

                          // Use the first filtered entry to extract quiz metadata (title/difficulty)
                          final quizTitle = _selectedQuiz?.title ?? items.first.quizTitle ?? 'Quiz';
                          final quizDifficulty = _selectedQuiz?.difficulty ?? items.first.quizDifficulty;

                          return Column(
                            children: [
                              // Clear header with quiz info so users know what leaderboard they view
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            quizTitle,
                                            style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            '${items.length} meilleurs scores (≥ 4)',
                                            style: Theme.of(context).textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (quizDifficulty != null && quizDifficulty.isNotEmpty)
                                      Chip(
                                        label: Text(quizDifficulty),
                                        backgroundColor: _getDifficultyColor(quizDifficulty).withOpacity(0.12),
                                        labelStyle: TextStyle(color: _getDifficultyColor(quizDifficulty)),
                                      ),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              // The actual filtered list
                              Expanded(
                                child: ListView.separated(
                                  itemCount: items.length,
                                  separatorBuilder: (_, __) => const Divider(height: 1),
                                  itemBuilder: (context, idx) {
                                    final entry = items[idx];
                                    final rank = idx + 1;
                                    final isYou = entry.username == currentUsername;

                                    final tileColor =
                                    isYou ? primaryColor.withOpacity(0.08) : Colors.transparent;

                                    // Medal for top 3
                                    Widget? rankWidget;
                                    if (rank == 1) {
                                      rankWidget = const Text('🥇', style: TextStyle(fontSize: 24));
                                    } else if (rank == 2) {
                                      rankWidget = const Text('🥈', style: TextStyle(fontSize: 24));
                                    } else if (rank == 3) {
                                      rankWidget = const Text('🥉', style: TextStyle(fontSize: 24));
                                    } else {
                                      rankWidget = CircleAvatar(
                                        backgroundColor: isYou ? primaryColor : surfaceColor,
                                        radius: 16,
                                        child: Text(
                                          rank.toString(),
                                          style: TextStyle(
                                            color: isYou ? Colors.white : primaryColor,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      );
                                    }

                                    return Container(
                                      color: tileColor,
                                      child: ListTile(
                                        leading: SizedBox(
                                          width: 40,
                                          child: Center(child: rankWidget),
                                        ),
                                        title: Text(
                                          entry.username,
                                          style: TextStyle(
                                            fontWeight: isYou ? FontWeight.w700 : FontWeight.w600,
                                            color: Theme.of(context).colorScheme.onSurface,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            if (entry.userTotalScore != null)
                                              Text('Total de points: ${entry.userTotalScore}', style: const TextStyle(fontSize: 12)),
                                            if (entry.createdAt != null)
                                              Text(
                                                '${entry.createdAt!.toLocal()}'.split('.').first,
                                                style: const TextStyle(fontSize: 12),
                                              ),
                                          ],
                                        ),
                                        trailing: Column(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${entry.score}${entry.maxScore != null ? ' / ${entry.maxScore}' : ''}',
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                            ),
                                            if (entry.percentage != null)
                                              Container(
                                                margin: const EdgeInsets.only(top: 6),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                decoration: BoxDecoration(
                                                  color: primaryColor.withOpacity(0.12),
                                                  borderRadius: BorderRadius.circular(12),
                                                ),
                                                child: Text(
                                                  '${entry.percentage!.round()}%',
                                                  style: TextStyle(color: primaryColor, fontSize: 12, fontWeight: FontWeight.w600),
                                                ),
                                              ),
                                          ],
                                        ),
                                        // Preview action: tap the tile to open a small preview dialog
                                        onTap: () async {
                                          await _showPreviewDialog(context, entry);
                                        },
                                        dense: false,
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}