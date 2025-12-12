// lib/src/features/home/home_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/providers.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/ui/card_rounded.dart';
import '../../shared/ui/rounded_button.dart';

class HomePage extends ConsumerStatefulWidget {
  const HomePage({super.key});

  @override
  ConsumerState<HomePage> createState() => _HomePageState();
}

class _HomePageState extends ConsumerState<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _searchFocusNode.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    setState(() {
      _searchQuery = value.trim().toLowerCase();
    });
  }

  void _clearSearch() {
    _searchController.clear();
    _searchFocusNode.unfocus();
    setState(() {
      _searchQuery = '';
    });
  }

  bool get _isSearchActive => _searchQuery.isNotEmpty;

  String _truncate(String text, {int maxLen = 70}) {
    if (text.isEmpty) return text;
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}...';
  }

  String _readFirstStringField(dynamic obj, List<String> keys) {
    if (obj == null) return '';
    try {
      if (obj is Map) {
        for (final k in keys) {
          if (obj.containsKey(k) && obj[k] != null) {
            return obj[k].toString();
          }
        }
        return '';
      } else {
        final dyn = obj as dynamic;
        for (final k in keys) {
          try {
            final value = dynToProperty(dyn, k);
            if (value != null) return value.toString();
          } catch (_) {}
        }
        return '';
      }
    } catch (_) {
      return '';
    }
  }

  dynamic dynToProperty(dynamic dyn, String propName) {
    try {
      switch (propName) {
        case 'title':
          return dyn.title;
        case 'name':
          return dyn.name;
        case 'difficulty':
          return dyn.difficulty;
        case 'description':
          return dyn.description;
        case 'subtitle':
          return dyn.subtitle;
        case 'questions':
          return dyn.questions;
        case 'id':
          return dyn.id;
        case 'category':
          return dyn.category;
        default:
          break;
      }
    } catch (_) {}

    try {
      final toJson = dyn.toJson;
      if (toJson is Function) {
        final result = toJson();
        if (result is Map && result.containsKey(propName)) {
          return result[propName];
        }
      }
    } catch (_) {}
    return null;
  }

  bool _isMediumDifficulty(String difficulty) {
    final d = difficulty.toLowerCase();
    return d.contains('medium') || d.contains('intermediate') || d.contains('moyen');
  }

  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
      case 'facile':
        return Colors.green;
      case 'medium':
      case 'moyen':
      case 'intermediate':
        return Colors.orange;
      case 'hard':
      case 'difficile':
        return Colors.red;
      default:
        return AppColors.primary;
    }
  }

  List<dynamic> _filterQuizzes(List<dynamic> quizzes) {
    if (_searchQuery.isEmpty) return [];

    return quizzes.where((quiz) {
      final title = _readFirstStringField(quiz, ['title', 'name']).toLowerCase();
      final description = _readFirstStringField(quiz, ['description', 'subtitle']).toLowerCase();
      final difficulty = _readFirstStringField(quiz, ['difficulty']).toLowerCase();

      String categoryName = '';
      try {
        if (quiz is Map && quiz['category'] is Map) {
          categoryName = (quiz['category']['name'] ?? '').toString().toLowerCase();
        } else {
          final cat = dynToProperty(quiz, 'category');
          if (cat != null) {
            try {
              categoryName = (cat.name ?? '').toString().toLowerCase();
            } catch (_) {}
          }
        }
      } catch (_) {}

      return title.contains(_searchQuery) ||
          description.contains(_searchQuery) ||
          difficulty.contains(_searchQuery) ||
          categoryName.contains(_searchQuery);
    }).toList();
  }

  List<dynamic> _filterCategories(List<dynamic> categories) {
    if (_searchQuery.isEmpty) return [];

    return categories.where((category) {
      String name = '';
      String description = '';
      try {
        name = (category.name ?? '').toString().toLowerCase();
        description = (category.description ?? '').toString().toLowerCase();
      } catch (_) {
        if (category is Map) {
          name = (category['name'] ?? '').toString().toLowerCase();
          description = (category['description'] ?? '').toString().toLowerCase();
        }
      }
      return name.contains(_searchQuery) || description.contains(_searchQuery);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(categoriesListProvider);
    final quizzesAsync = ref.watch(quizzesListProvider);

    final base = AppColors.primary;
    final accentPalette = <Color>[
      base,
      Color.lerp(base, Colors.black, 0.06)!,
      Color.lerp(base, Colors.black, 0.12)!,
      Color.lerp(base, Colors.white, 0.06)!,
      Color.lerp(base, Colors.blueGrey, 0.12)!,
      Color.lerp(base, Colors.deepPurple, 0.12)!,
    ];

    final bool hasFocus = _searchFocusNode.hasFocus;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Accueil')),
      body: GestureDetector(
        onTap: () {
          // Unfocus search when tapping outside
          FocusScope.of(context).unfocus();
        },
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: hasFocus
                        ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 4),
                      ),
                    ]
                        : [],
                  ),
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      prefixIcon: Icon(
                        Icons.search,
                        color: hasFocus ? AppColors.primary : AppColors.muted,
                      ),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                        icon: const Icon(Icons.close, size: 20),
                        onPressed: _clearSearch,
                        color: AppColors.muted,
                      )
                          : null,
                      hintText: 'Rechercher un quiz, une catégorie...',
                      hintStyle: TextStyle(color: AppColors.muted.withOpacity(0.7)),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: AppColors.primary, width: 2),
                      ),
                      filled: true,
                      fillColor: hasFocus
                          ? Theme.of(context).colorScheme.surface
                          : Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.6),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Show search results or normal content
                if (_isSearchActive)
                  _buildSearchResults(quizzesAsync, categoriesAsync, accentPalette)
                else
                  _buildNormalContent(categoriesAsync, quizzesAsync, accentPalette),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResults(
      AsyncValue<List<dynamic>> quizzesAsync,
      AsyncValue<List<dynamic>> categoriesAsync,
      List<Color> accentPalette,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Search header
        Row(
          children: [
            Icon(Icons.search, color: AppColors.primary, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'Résultats pour "$_searchQuery"',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            TextButton.icon(
              onPressed: _clearSearch,
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Effacer'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.muted,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Quiz results
        quizzesAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(20),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (e, st) => Center(child: Text('Erreur: $e')),
          data: (quizzes) {
            final filteredQuizzes = _filterQuizzes(quizzes);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Quizzes section header
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.quiz, size: 16, color: AppColors.primary),
                      const SizedBox(width: 6),
                      Text(
                        'Quizzes (${filteredQuizzes.length})',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                if (filteredQuizzes.isEmpty)
                  _buildEmptySearchResult('quiz')
                else
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: filteredQuizzes.length > 10 ? 10 : filteredQuizzes.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, idx) {
                      final quiz = filteredQuizzes[idx];
                      return _buildSearchQuizCard(quiz, accentPalette[idx % accentPalette.length]);
                    },
                  ),

                if (filteredQuizzes.length > 10) ...[
                  const SizedBox(height: 12),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('${filteredQuizzes.length - 10} autres résultats...')),
                        );
                      },
                      child: Text('Voir ${filteredQuizzes.length - 10} autres résultats'),
                    ),
                  ),
                ],
              ],
            );
          },
        ),

        const SizedBox(height: 24),

        // Category results
        categoriesAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (e, st) => const SizedBox.shrink(),
          data: (categories) {
            final filteredCategories = _filterCategories(categories);

            if (filteredCategories.isEmpty) return const SizedBox.shrink();

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.category, size: 16, color: Colors.orange),
                      const SizedBox(width: 6),
                      Text(
                        'Catégories (${filteredCategories.length})',
                        style: TextStyle(
                          color: Colors.orange,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),

                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: filteredCategories.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final category = filteredCategories[idx];
                    return _buildSearchCategoryCard(category);
                  },
                ),
              ],
            );
          },
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget _buildSearchQuizCard(dynamic quiz, Color accent) {
    final title = _readFirstStringField(quiz, ['title', 'name']);
    final description = _readFirstStringField(quiz, ['description', 'subtitle']);
    final difficulty = _readFirstStringField(quiz, ['difficulty']);

    int questionCount = 0;
    int quizId = 0;
    String categoryName = '';

    try {
      if (quiz is Map) {
        final qs = quiz['questions'];
        if (qs is List) questionCount = qs.length;
        quizId = int.tryParse((quiz['id'] ?? quiz['quizId'] ?? 0).toString()) ?? 0;
        if (quiz['category'] is Map) {
          categoryName = quiz['category']['name']?.toString() ?? '';
        }
      } else {
        try {
          final qs = dynToProperty(quiz, 'questions');
          if (qs is List) questionCount = qs.length;
        } catch (_) {}
        try {
          final idv = dynToProperty(quiz, 'id');
          quizId = idv != null ? int.tryParse(idv.toString()) ?? 0 : 0;
        } catch (_) {}
        try {
          final cat = dynToProperty(quiz, 'category');
          if (cat != null) {
            categoryName = cat.name?.toString() ?? '';
          }
        } catch (_) {}
      }
    } catch (_) {}

    return GestureDetector(
      onTap: () {
        if (quizId > 0) {
          _clearSearch();
          GoRouter.of(context).go('/quiz/$quizId');
        }
      },
      child: CardRounded(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            // Quiz icon with accent color
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accent, Color.lerp(accent, Colors.black, 0.2)!],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  title.isNotEmpty ? title[0].toUpperCase() : 'Q',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),

            // Quiz info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.isEmpty ? 'Quiz sans titre' : title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (categoryName.isNotEmpty) ...[
                        Icon(Icons.folder_outlined, size: 12, color: AppColors.muted),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            categoryName,
                            style: TextStyle(color: AppColors.muted, fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Icon(Icons.help_outline, size: 12, color: AppColors.muted),
                      const SizedBox(width: 4),
                      Text(
                        '$questionCount questions',
                        style: TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _truncate(description, maxLen: 60),
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(width: 8),

            // Difficulty badge and play button
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (difficulty.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: _getDifficultyColor(difficulty).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      difficulty,
                      style: TextStyle(
                        color: _getDifficultyColor(difficulty),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Icon(
                  Icons.play_circle_fill,
                  color: accent,
                  size: 28,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchCategoryCard(dynamic category) {
    String name = '';
    String description = '';
    int? catId;

    try {
      name = category.name ?? 'Catégorie';
      description = category.description ?? '';
      catId = category.id;
    } catch (_) {
      if (category is Map) {
        name = category['name']?.toString() ?? 'Catégorie';
        description = category['description']?.toString() ?? '';
        catId = int.tryParse(category['id']?.toString() ?? '');
      }
    }

    return GestureDetector(
      onTap: () {
        _clearSearch();
        GoRouter.of(context).go('/quizzes/${catId ?? 0}');
      },
      child: CardRounded(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : 'C',
                  style: TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                  if (description.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      _truncate(description, maxLen: 80),
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptySearchResult(String type) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            Icons.search_off,
            size: 48,
            color: AppColors.muted.withOpacity(0.5),
          ),
          const SizedBox(height: 12),
          Text(
            'Aucun $type trouvé',
            style: TextStyle(
              color: AppColors.muted,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Essayez avec d\'autres mots-clés',
            style: TextStyle(
              color: AppColors.muted.withOpacity(0.7),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalContent(
      AsyncValue<List<dynamic>> categoriesAsync,
      AsyncValue<List<dynamic>> quizzesAsync,
      List<Color> accentPalette,
      ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Categories
        Text('Catégories', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        SizedBox(
          height: 150,
          child: categoriesAsync.when(
            data: (categories) {
              if (categories.isEmpty) return const Center(child: Text('Aucune catégorie'));
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final c = categories[idx];
                  String name = '';
                  String description = '';
                  int? catId;

                  try {
                    name = c.name ?? 'Inconnu';
                    description = c.description ?? '';
                    catId = c.id;
                  } catch (_) {
                    if (c is Map) {
                      name = c['name']?.toString() ?? 'Inconnu';
                      description = c['description']?.toString() ?? '';
                      catId = int.tryParse(c['id']?.toString() ?? '');
                    }
                  }

                  final truncatedDesc = _truncate(description, maxLen: 70);

                  return SizedBox(
                    width: 280,
                    height: 120,
                    child: CardRounded(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 16,
                                backgroundColor: AppColors.primary.withOpacity(0.12),
                                child: Text(
                                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                                  style: TextStyle(
                                    color: AppColors.primary,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      truncatedDesc.isEmpty ? 'Aucune description' : truncatedDesc,
                                      style: const TextStyle(
                                        color: AppColors.muted,
                                        fontSize: 11,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: SizedBox(
                              width: 120,
                              height: 44,
                              child: ElevatedButton(
                                onPressed: () {
                                  GoRouter.of(context).go('/quizzes/${catId ?? 0}');
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text('Jouer', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) => Center(child: Text('Échec du chargement des catégories: $e')),
          ),
        ),

        const SizedBox(height: 12),

        // Recommended header
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Recommandés pour vous', style: Theme.of(context).textTheme.titleLarge),
            Row(
              children: [
                Text('Glissez', style: TextStyle(color: AppColors.muted, fontSize: 13)),
                const SizedBox(width: 6),
                Icon(Icons.chevron_right, size: 18, color: AppColors.muted),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),

        // Recommendations
        SizedBox(
          height: 260,
          child: quizzesAsync.when(
            loading: () => Center(
              child: CardRounded(
                padding: const EdgeInsets.all(18),
                child: SizedBox(
                  width: double.infinity,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: const [
                      CircularProgressIndicator(),
                      SizedBox(height: 12),
                      Text('Chargement des recommandations...'),
                    ],
                  ),
                ),
              ),
            ),
            error: (e, st) => Center(child: Text('Impossible de charger les recommandations: $e')),
            data: (quizzes) {
              final recCandidates = quizzes.isEmpty ? <dynamic>[] : quizzes.take(12).toList();

              if (recCandidates.isEmpty) {
                return ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    const SizedBox(width: 6),
                    SizedBox(
                      width: 320,
                      child: CardRounded(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Vos prochains quiz', style: Theme.of(context).textTheme.titleMedium),
                            const SizedBox(height: 8),
                            Text(
                              'Trouvez des quiz courts et amusants pour vous entraîner chaque jour.',
                              style: TextStyle(color: AppColors.muted),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: RoundedButton(
                                    label: 'Découvrir',
                                    onPressed: () => GoRouter.of(context).go('/quizzes/0'),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                );
              }

              int mediumIndex = -1;
              for (var i = 0; i < recCandidates.length; i++) {
                final d = _readFirstStringField(recCandidates[i], ['difficulty']);
                if (d.isNotEmpty && _isMediumDifficulty(d)) {
                  mediumIndex = i;
                  break;
                }
              }

              final ordered = <dynamic>[];
              if (mediumIndex >= 0) {
                ordered.add(recCandidates[mediumIndex]);
                for (var i = 0; i < recCandidates.length && ordered.length < 8; i++) {
                  if (i == mediumIndex) continue;
                  ordered.add(recCandidates[i]);
                }
              } else {
                ordered.addAll(recCandidates.take(8));
              }

              final recs = ordered.take(8).toList();

              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 12),
                itemCount: recs.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, idx) {
                  final q = recs[idx];
                  final title = _readFirstStringField(q, ['title', 'name']).isEmpty
                      ? 'Titre du quiz'
                      : _readFirstStringField(q, ['title', 'name']);
                  final difficulty = _readFirstStringField(q, ['difficulty']);
                  final desc = _readFirstStringField(q, ['description', 'subtitle']);
                  int questionCount = 0;
                  int quizId = 0;

                  try {
                    if (q is Map) {
                      final qs = q['questions'];
                      if (qs is List) questionCount = qs.length;
                      quizId = int.tryParse((q['id'] ?? q['quizId'] ?? 0).toString()) ?? 0;
                    } else {
                      try {
                        final qs = dynToProperty(q, 'questions');
                        if (qs is List) questionCount = qs.length;
                      } catch (_) {}
                      try {
                        final idv = dynToProperty(q, 'id');
                        quizId = idv != null ? int.tryParse(idv.toString()) ?? 0 : 0;
                      } catch (_) {}
                    }
                  } catch (_) {}

                  final accent = accentPalette[idx % accentPalette.length];
                  final accentMuted = accent.withOpacity(0.12);
                  final accentDark = Color.lerp(accent, Colors.black, 0.16)!;

                  if (idx == 0) {
                    return GestureDetector(
                      onTap: () {
                        if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                      },
                      child: SizedBox(
                        width: 360,
                        child: CardRounded(
                          padding: const EdgeInsets.all(16),
                          child: Container(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [accent, accentDark],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(title,
                                    style: const TextStyle(
                                        color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 8),
                                if (difficulty.isNotEmpty)
                                  Chip(
                                    label: Text(difficulty, style: TextStyle(color: accent)),
                                    backgroundColor: Colors.white,
                                  ),
                                const SizedBox(height: 10),
                                Expanded(
                                  child: Text(_truncate(desc, maxLen: 120),
                                      style: const TextStyle(color: Colors.white70)),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      flex: 2,
                                      child: ElevatedButton.icon(
                                        onPressed: () {
                                          if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                                        },
                                        icon: const Icon(Icons.play_arrow),
                                        label: const Text('Commencer'),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.white,
                                          foregroundColor: accent,
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      flex: 1,
                                      child: OutlinedButton(
                                        onPressed: () {
                                          ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(content: Text('Aperçu en développement')));
                                        },
                                        child: const Text('Aperçu'),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: Colors.white,
                                          side: const BorderSide(color: Colors.white24),
                                          padding: const EdgeInsets.symmetric(vertical: 12),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  } else if (idx == 1 || idx == 2) {
                    return SizedBox(
                      width: 300,
                      child: CardRounded(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor: accentMuted,
                                  child: Text(title.isNotEmpty ? title[0].toUpperCase() : 'Q',
                                      style: TextStyle(color: accent)),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(title,
                                        style: const TextStyle(fontWeight: FontWeight.bold),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis)),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Text(
                                '$questionCount questions • Durée approx: ${(questionCount * 20).clamp(1, 999)}s',
                                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                            const SizedBox(height: 8),
                            Text(_truncate(desc, maxLen: 80),
                                style: const TextStyle(color: AppColors.muted)),
                            const Spacer(),
                            Row(
                              children: [
                                Expanded(
                                  child: ElevatedButton(
                                    onPressed: () {
                                      if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                                    },
                                    style: ElevatedButton.styleFrom(
                                        backgroundColor: accent,
                                        padding: const EdgeInsets.symmetric(vertical: 12),
                                        foregroundColor: Colors.white),
                                    child:
                                    const Text('Commencer', style: TextStyle(color: Colors.white)),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  } else {
                    return SizedBox(
                      width: 220,
                      child: CardRounded(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: const TextStyle(fontWeight: FontWeight.w600),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis),
                            const SizedBox(height: 6),
                            Text(_truncate(desc, maxLen: 60),
                                style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                            const Spacer(),
                            Row(
                              children: [
                                Text('$questionCount q',
                                    style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                                const Spacer(),
                                IconButton(
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                  onPressed: () {
                                    if (quizId > 0) GoRouter.of(context).go('/quiz/$quizId');
                                  },
                                  icon: Icon(Icons.play_circle_fill, color: accent),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }
                },
              );
            },
          ),
        ),

        const SizedBox(height: 12),

        // Footer suggestions
        Text('Nouveautés & Suggestions', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        SizedBox(
          width: double.infinity,
          child: CardRounded(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Besoin d\'inspiration ?', style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(
                  'Essayez un quiz aléatoire chaque jour pour progresser.',
                  style: TextStyle(color: AppColors.muted),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Mode aléatoire en développement')),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text("J'en veux un",
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }
}