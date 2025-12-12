// lib/src/features/stats/stats_page.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../../shared/theme/app_theme.dart';
import '../../shared/ui/rounded_button.dart';
import '../auth/auth_service.dart';
import 'models/score_history.dart';

class StatsPage extends ConsumerStatefulWidget {
  const StatsPage({super.key});

  @override
  ConsumerState<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends ConsumerState<StatsPage> {
  static const String _baseUrl = 'http://10.0.2.2:8080';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  List<ScoreHistory> _scores = [];
  bool _isLoading = true;
  String? _errorMessage;
  bool _hasFetched = false;

  @override
  void initState() {
    super.initState();
    // Refresh user data when stats page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authServiceProvider).refreshUser();
    });
  }

  Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<void> _fetchScores(int userId) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final token = await _getToken();
      
      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final response = await http.get(
        Uri.parse('$_baseUrl/api/users/$userId/scores'),
        headers: headers,
      );

      debugPrint('Scores response: ${response.statusCode} - ${response.body}');

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        setState(() {
          _scores = data
              .map((e) => ScoreHistory.fromJson(e as Map<String, dynamic>))
              .toList();
          _isLoading = false;
          _hasFetched = true;
        });
      } else {
        setState(() {
          _errorMessage =
              'Erreur lors du chargement des scores (${response.statusCode})';
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching scores: $e');
      setState(() {
        _errorMessage = 'Erreur: $e';
        _isLoading = false;
      });
    }
  }

  // Stats calculations
  int get totalQuizzes => _scores.length;

  double get averageScore {
    if (_scores.isEmpty) return 0;
    final total =
        _scores.fold<double>(0, (sum, s) => sum + (s.percentage ?? 0));
    return total / _scores.length;
  }

  int get totalPoints {
    return _scores.fold<int>(0, (sum, s) => sum + (s.score ?? 0));
  }

  int get totalMaxPoints {
    return _scores.fold<int>(0, (sum, s) => sum + (s.maxScore ?? 0));
  }

  Map<String, List<ScoreHistory>> get scoresByCategory {
    final map = <String, List<ScoreHistory>>{};
    for (final score in _scores) {
      final categoryName = score.quiz?.category?.name ?? 'Non catégorisé';
      map.putIfAbsent(categoryName, () => []).add(score);
    }
    return map;
  }

  Map<String, double> get averageByCategory {
    final map = <String, double>{};
    for (final entry in scoresByCategory.entries) {
      final total =
          entry.value.fold<double>(0, (sum, s) => sum + (s.percentage ?? 0));
      map[entry.key] = total / entry.value.length;
    }
    return map;
  }

  String? get bestCategory {
    if (averageByCategory.isEmpty) return null;
    return averageByCategory.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;
  }

  String? get worstCategory {
    if (averageByCategory.isEmpty) return null;
    return averageByCategory.entries
        .reduce((a, b) => a.value < b.value ? a : b)
        .key;
  }

  int get perfectScores {
    return _scores.where((s) => (s.percentage ?? 0) == 100).length;
  }

  List<ScoreHistory> get recentScores {
    final sorted = List<ScoreHistory>.from(_scores)
      ..sort((a, b) {
        final dateA = a.createdAtDateTime;
        final dateB = b.createdAtDateTime;
        if (dateA == null || dateB == null) return 0;
        return dateB.compareTo(dateA);
      });
    return sorted.take(5).toList();
  }

  ScoreHistory? get bestScore {
    if (_scores.isEmpty) return null;
    return _scores
        .reduce((a, b) => (a.percentage ?? 0) > (b.percentage ?? 0) ? a : b);
  }

  String _formatDate(String? dateStr) {
    if (dateStr == null) return '-';
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) return Colors.green;
    if (percentage >= 60) return Colors.lightGreen;
    if (percentage >= 40) return Colors.orange;
    return Colors.red;
  }

  int? _currentUserId;

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserStreamProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistiques'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(authServiceProvider).refreshUser();
              if (_currentUserId != null) {
                _fetchScores(_currentUserId!);
              }
            },
            tooltip: 'Actualiser',
          ),
        ],
      ),
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: userAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, st) => Center(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Erreur: $e', textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  RoundedButton(
                    label: 'Réessayer',
                    onPressed: () {
                      ref.invalidate(currentUserStreamProvider);
                    },
                  ),
                ],
              ),
            ),
          ),
          data: (user) {
            if (user == null) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person_off_outlined, size: 64, color: AppColors.muted),
                    const SizedBox(height: 16),
                    const Text(
                      'Vous n\'êtes pas connecté',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    RoundedButton(
                      label: 'Réessayer',
                      onPressed: () => ref.invalidate(currentUserStreamProvider),
                    ),
                  ],
                ),
              );
            }

            final userId = user.id;
            if (userId == null) {
              return const Center(child: Text('Erreur: ID utilisateur manquant'));
            }

            // Store userId and fetch scores if not already fetched
            if (_currentUserId != userId || (!_hasFetched && !_isLoading)) {
              _currentUserId = userId;
              WidgetsBinding.instance.addPostFrameCallback((_) {
                _fetchScores(userId);
              });
            }

            if (_isLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (_errorMessage != null) {
              return _buildErrorWidget(userId);
            }

            if (_scores.isEmpty) {
              return _buildEmptyWidget();
            }

            return _buildStatsContent(theme);
          },
        ),
      ),
    );
  }

  Widget _buildErrorWidget(int userId) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline, size: 64, color: Colors.red.shade300),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            RoundedButton(
              label: 'Réessayer',
              onPressed: () => _fetchScores(userId),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.quiz_outlined, size: 64, color: AppColors.muted),
            const SizedBox(height: 16),
            const Text(
              'Aucun quiz complété',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Complétez des quiz pour voir vos statistiques ici.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: AppColors.muted),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatsContent(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Overview Cards
          _buildOverviewSection(theme),
          const SizedBox(height: 24),

          // Performance Summary
          _buildPerformanceSummary(theme),
          const SizedBox(height: 24),

          // Category Breakdown
          _buildCategoryBreakdown(theme),
          const SizedBox(height: 24),

          // Recent Activity
          _buildRecentActivity(theme),
        ],
      ),
    );
  }

  Widget _buildOverviewSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Vue d\'ensemble',
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Quiz complétés',
                totalQuizzes.toString(),
                Icons.assignment_turned_in,
                AppColors.primary,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Score moyen',
                '${averageScore.toStringAsFixed(1)}%',
                Icons.percent,
                _getScoreColor(averageScore),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                'Points totaux',
                '$totalPoints / $totalMaxPoints',
                Icons.stars,
                Colors.amber,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildStatCard(
                'Scores parfaits',
                perfectScores.toString(),
                Icons.emoji_events,
                Colors.purple,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(
      String label, String value, IconData icon, Color color) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              value,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPerformanceSummary(ThemeData theme) {
    final best = bestScore;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Performance',
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                if (bestCategory != null)
                  _buildPerformanceRow(
                    'Meilleure catégorie',
                    bestCategory!,
                    '${averageByCategory[bestCategory]?.toStringAsFixed(1)}%',
                    Icons.trending_up,
                    Colors.green,
                  ),
                if (bestCategory != null) const Divider(height: 24),
                if (worstCategory != null && worstCategory != bestCategory)
                  _buildPerformanceRow(
                    'À améliorer',
                    worstCategory!,
                    '${averageByCategory[worstCategory]?.toStringAsFixed(1)}%',
                    Icons.trending_down,
                    Colors.orange,
                  ),
                if (worstCategory != null && worstCategory != bestCategory)
                  const Divider(height: 24),
                if (best != null)
                  _buildPerformanceRow(
                    'Meilleur score',
                    best.quiz?.title ?? 'Quiz',
                    '${best.percentage?.toStringAsFixed(1)}%',
                    Icons.emoji_events,
                    Colors.amber,
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPerformanceRow(
      String label, String title, String value, IconData icon, Color color) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(fontSize: 12, color: AppColors.muted),
              ),
              Text(
                title,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryBreakdown(ThemeData theme) {
    final categories = averageByCategory.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Par catégorie',
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: categories.asMap().entries.map((entry) {
                final index = entry.key;
                final category = entry.value;
                final quizCount = scoresByCategory[category.key]?.length ?? 0;
                return Column(
                  children: [
                    if (index > 0) const SizedBox(height: 16),
                    _buildCategoryRow(
                      category.key,
                      category.value,
                      quizCount,
                    ),
                    if (index < categories.length - 1)
                      const Divider(height: 24),
                  ],
                );
              }).toList(),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCategoryRow(String name, double percentage, int quizCount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                name,
                style:
                    const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              '$quizCount quiz${quizCount > 1 ? 's' : ''}',
              style: TextStyle(fontSize: 12, color: AppColors.muted),
            ),
            const SizedBox(width: 8),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _getScoreColor(percentage),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey.shade200,
            valueColor:
                AlwaysStoppedAnimation<Color>(_getScoreColor(percentage)),
            minHeight: 8,
          ),
        ),
      ],
    );
  }

  Widget _buildRecentActivity(ThemeData theme) {
    if (recentScores.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Activité récente',
          style:
              theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        Card(
          elevation: 2,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: recentScores.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final score = recentScores[index];
              return ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color:
                        _getScoreColor(score.percentage ?? 0).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: Text(
                      '${score.percentage?.toStringAsFixed(0)}%',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(score.percentage ?? 0),
                      ),
                    ),
                  ),
                ),
                title: Text(
                  score.quiz?.title ?? 'Quiz',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                subtitle: Text(
                  '${score.quiz?.category?.name ?? '-'} • ${_formatDate(score.createdAt)}',
                  style: TextStyle(fontSize: 12, color: AppColors.muted),
                ),
                trailing: Text(
                  '${score.score}/${score.maxScore}',
                  style: TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
