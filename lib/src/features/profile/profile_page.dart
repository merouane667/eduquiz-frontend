// lib/src/features/profile/profile_page.dart
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import '../../shared/theme/app_theme.dart';
import '../auth/auth_service.dart';
import '../../shared/ui/rounded_button.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  static const _baseUrl = 'http://10.0.2.2:8080';
  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  void initState() {
    super.initState();
    // Refresh user data when profile page loads
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(authServiceProvider).refreshUser();
    });
  }

  Future<String?> _getToken() async {
    return await _storage.read(key: 'auth_token');
  }

  Future<List<Map<String, dynamic>>> _fetchBookmarkedQuizzes(int userId) async {
    try {
      final token = await _getToken();
      final uri = Uri.parse('$_baseUrl/api/users/$userId/bookmarks');

      final headers = <String, String>{
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }

      final res = await http.get(uri, headers: headers);

      debugPrint('Bookmarks response: ${res.statusCode} - ${res.body}');

      if (res.statusCode == 200) {
        final body = json.decode(res.body);
        if (body is List) {
          return body.cast<dynamic>().map((e) => e as Map<String, dynamic>).toList();
        } else if (body is Map && body.containsKey('content')) {
          return (body['content'] as List).cast<dynamic>().map((e) => e as Map<String, dynamic>).toList();
        }
      }
    } catch (e) {
      debugPrint('Error fetching bookmarks: $e');
    }
    return [];
  }

  Future<bool> _removeBookmark(int quizId, int userId) async {
    try {
      final uri = Uri.parse('$_baseUrl/api/quizzes/$quizId/bookmark');

      final res = await http.delete(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: json.encode({'userId': userId}),
      );

      debugPrint('Remove bookmark response: ${res.statusCode}');

      return res.statusCode == 204 || res.statusCode == 200;
    } catch (e) {
      debugPrint('Error removing bookmark: $e');
      return false;
    }
  }

  void _openBookmarksSheet(BuildContext context, int userId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _BookmarksSheetContent(
          userId: userId,
          fetchBookmarks: _fetchBookmarkedQuizzes,
          removeBookmark: _removeBookmark,
          getDifficultyColor: _getDifficultyColor,
          formatDate: _formatDate,
          parentContext: context,
        );
      },
    );
  }

  String _formatDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr);
      return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
    } catch (_) {
      return dateStr;
    }
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'facile':
      case 'easy':
        return Colors.green;
      case 'moyen':
      case 'medium':
        return Colors.orange;
      case 'difficile':
      case 'hard':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final userAsync = ref.watch(currentUserStreamProvider);
    final auth = ref.read(authServiceProvider);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(authServiceProvider).refreshUser();
            },
            tooltip: 'Actualiser le profil',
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
                      ref.refresh(currentUserStreamProvider);
                    },
                  ),
                  const SizedBox(height: 8),
                  RoundedButton(
                    label: 'Se connecter',
                    onPressed: () => GoRouter.of(context).go('/login'),
                    style: RoundedButtonStyle.outline,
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
                    const Text(
                      'Vous n\'êtes pas connecté',
                      style: TextStyle(fontSize: 18),
                    ),
                    const SizedBox(height: 12),
                    RoundedButton(
                      label: 'Se connecter',
                      onPressed: () => GoRouter.of(context).go('/login'),
                    ),
                    const SizedBox(height: 8),
                    RoundedButton(
                      label: 'Réessayer',
                      onPressed: () => ref.refresh(currentUserStreamProvider),
                      style: RoundedButtonStyle.outline,
                    ),
                  ],
                ),
              );
            }

            final avatar = (user.avatarUrl != null && user.avatarUrl!.isNotEmpty)
                ? NetworkImage(user.avatarUrl!)
                : null;
            final username = user.username ?? '—';
            final email = user.email ?? '—';
            final score = (user.scoreTotal ?? 0).toString();
            final levelText = (user.level != null && user.level.toString().isNotEmpty)
                ? user.level.toString()
                : '-';
            final userId = user.id;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Profile Header
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.primary.withOpacity(0.1),
                    backgroundImage: avatar,
                    child: avatar == null
                        ? Text(
                      username.isNotEmpty ? username[0].toUpperCase() : 'U',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primary,
                      ),
                    )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    username,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    email,
                    style: TextStyle(
                      fontSize: 16,
                      color: AppColors.muted,
                    ),
                  ),
                  const SizedBox(height: 32),

                  // Stats Card
                  Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 24,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildStatColumn(
                            'Points',
                            score,
                            Icons.stars,
                            theme,
                            valueFontSize: 24,
                          ),
                          Container(
                            width: 1,
                            height: 50,
                            color: Colors.grey.withOpacity(0.3),
                          ),
                          _buildStatColumn(
                            'Niveau',
                            levelText,
                            Icons.trending_up,
                            theme,
                            valueFontSize: 16,
                            valueFontWeight: FontWeight.w600,
                            valueColor: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bookmarks Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.bookmark),
                      label: const Text('Mes quiz favoris'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () {
                        if (userId != null) {
                          _openBookmarksSheet(context, userId);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Erreur: utilisateur non connecté')),
                          );
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Action Buttons
                  SizedBox(
                    width: double.infinity,
                    child: RoundedButton(
                      label: 'Modifier le profil',
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Modification du profil bientôt disponible!'),
                          ),
                        );
                      },
                      style: RoundedButtonStyle.outline,
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: const Icon(Icons.logout),
                      label: const Text('Déconnexion'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                        elevation: 2,
                      ),
                      onPressed: () async {
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Déconnexion'),
                            content: const Text(
                              'Êtes-vous sûr de vouloir vous déconnecter?',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Annuler'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                                child: const Text('Déconnexion'),
                              ),
                            ],
                          ),
                        );

                        if (confirmed == true && context.mounted) {
                          await auth.logout();
                          ref.refresh(currentUserStreamProvider);
                          if (context.mounted) {
                            GoRouter.of(context).go('/login');
                          }
                        }
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildStatColumn(
      String label,
      String value,
      IconData icon,
      ThemeData theme, {
        double valueFontSize = 24,
        FontWeight valueFontWeight = FontWeight.bold,
        Color? valueColor,
      }) {
    return Column(
      children: [
        Icon(
          icon,
          color: AppColors.primary,
          size: 28,
        ),
        const SizedBox(height: 8),
        Text(
          value,
          style: TextStyle(
            fontSize: valueFontSize,
            fontWeight: valueFontWeight,
            color: valueColor ?? Colors.black,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: AppColors.muted,
          ),
        ),
      ],
    );
  }
}

// Separate StatefulWidget for the bookmarks sheet to manage its own state
class _BookmarksSheetContent extends StatefulWidget {
  final int userId;
  final Future<List<Map<String, dynamic>>> Function(int) fetchBookmarks;
  final Future<bool> Function(int, int) removeBookmark;
  final Color Function(String) getDifficultyColor;
  final String Function(String) formatDate;
  final BuildContext parentContext;

  const _BookmarksSheetContent({
    required this.userId,
    required this.fetchBookmarks,
    required this.removeBookmark,
    required this.getDifficultyColor,
    required this.formatDate,
    required this.parentContext,
  });

  @override
  State<_BookmarksSheetContent> createState() => _BookmarksSheetContentState();
}

class _BookmarksSheetContentState extends State<_BookmarksSheetContent> {
  late Future<List<Map<String, dynamic>>> _bookmarksFuture;
  final Set<int> _removingIds = {};

  @override
  void initState() {
    super.initState();
    _bookmarksFuture = widget.fetchBookmarks(widget.userId);
  }

  void _refreshBookmarks() {
    setState(() {
      _bookmarksFuture = widget.fetchBookmarks(widget.userId);
    });
  }

  Future<void> _handleRemoveBookmark(int quizId, String quizTitle) async {
    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Retirer des favoris'),
        content: Text('Voulez-vous retirer "$quizTitle" de vos favoris ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Retirer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      _removingIds.add(quizId);
    });

    final success = await widget.removeBookmark(quizId, widget.userId);

    if (mounted) {
      setState(() {
        _removingIds.remove(quizId);
      });

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('"$quizTitle" retiré des favoris'),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 2),
          ),
        );
        _refreshBookmarks();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erreur lors de la suppression'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  const Icon(Icons.bookmark, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    'Mes quiz favoris',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: _refreshBookmarks,
                    icon: const Icon(Icons.refresh),
                    tooltip: 'Actualiser',
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: _bookmarksFuture,
                builder: (innerContext, snap) {
                  if (snap.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snap.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 8),
                          Text('Erreur: ${snap.error}'),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: _refreshBookmarks,
                            child: const Text('Réessayer'),
                          ),
                        ],
                      ),
                    );
                  }

                  final bookmarks = snap.data ?? [];

                  if (bookmarks.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.bookmark_border,
                            size: 64,
                            color: AppColors.muted.withOpacity(0.5),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Aucun quiz favori',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColors.muted,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Ajoutez des quiz à vos favoris\npour les retrouver ici',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColors.muted.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: bookmarks.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (listContext, index) {
                      final bookmark = bookmarks[index];

                      // Structure API: {id, userId, quizId, quizTitle, createdAt}
                      final quizId = bookmark['quizId'] as int?;
                      final title = bookmark['quizTitle']?.toString() ?? 'Quiz sans titre';
                      final difficulty = bookmark['difficulty']?.toString() ?? '';
                      final categoryName = bookmark['categoryName']?.toString() ?? '';
                      final createdAt = bookmark['createdAt']?.toString() ?? '';
                      final isRemoving = quizId != null && _removingIds.contains(quizId);

                      return Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: InkWell(
                          onTap: isRemoving
                              ? null
                              : () {
                            if (quizId != null) {
                              Navigator.of(context).pop();
                              GoRouter.of(widget.parentContext).go('/quiz/$quizId');
                            }
                          },
                          borderRadius: BorderRadius.circular(12),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                Container(
                                  width: 50,
                                  height: 50,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.menu_book,
                                    color: AppColors.primary,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          if (categoryName.isNotEmpty) ...[
                                            Icon(
                                              Icons.category,
                                              size: 12,
                                              color: AppColors.muted,
                                            ),
                                            const SizedBox(width: 4),
                                            Flexible(
                                              child: Text(
                                                categoryName,
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: AppColors.muted,
                                                ),
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            const SizedBox(width: 8),
                                          ],
                                          if (difficulty.isNotEmpty)
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 6,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color: widget.getDifficultyColor(difficulty).withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(4),
                                              ),
                                              child: Text(
                                                difficulty,
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w500,
                                                  color: widget.getDifficultyColor(difficulty),
                                                ),
                                              ),
                                            ),
                                          if (categoryName.isEmpty && difficulty.isEmpty && createdAt.isNotEmpty)
                                            Text(
                                              'Ajouté le ${widget.formatDate(createdAt)}',
                                              style: TextStyle(
                                                fontSize: 11,
                                                color: AppColors.muted,
                                              ),
                                            ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // Action buttons
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // Play button
                                    IconButton(
                                      onPressed: isRemoving
                                          ? null
                                          : () {
                                        if (quizId != null) {
                                          Navigator.of(context).pop();
                                          GoRouter.of(widget.parentContext).go('/quiz/$quizId');
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.play_circle_fill,
                                        color: AppColors.primary,
                                        size: 28,
                                      ),
                                      tooltip: 'Jouer',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
                                    ),
                                    const SizedBox(width: 8),
                                    // Remove button
                                    isRemoving
                                        ? const SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.red,
                                      ),
                                    )
                                        : IconButton(
                                      onPressed: () {
                                        if (quizId != null) {
                                          _handleRemoveBookmark(quizId, title);
                                        }
                                      },
                                      icon: const Icon(
                                        Icons.bookmark_remove,
                                        color: Colors.red,
                                        size: 24,
                                      ),
                                      tooltip: 'Retirer des favoris',
                                      padding: EdgeInsets.zero,
                                      constraints: const BoxConstraints(),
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
            ),
          ],
        ),
      ),
    );
  }
}