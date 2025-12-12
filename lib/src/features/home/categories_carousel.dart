// lib/src/features/home/categories_carousel.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/providers.dart';

class CategoriesCarousel extends ConsumerWidget {
  const CategoriesCarousel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(categoriesListProvider);

    return categoriesAsync.when(
      loading: () => const SizedBox(
        height: 140,
        child: Center(child: CircularProgressIndicator()),
      ),
      error: (e, st) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text('Échec du chargement des catégories: $e')),
      ),
      data: (categories) {
        if (categories.isEmpty) {
          return const SizedBox(
            height: 120,
            child: Center(child: Text('Aucune catégorie')),
          );
        }

        return SizedBox(
          height: 160,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final category = categories[index];
              return _CategoryCard(
                category: category,
                onPlay: () {
                  final id = _extractId(category) ?? 0;
                  GoRouter.of(context).go('/quizzes/$id');
                },
              );
            },
          ),
        );
      },
    );
  }

  int? _extractId(dynamic cat) {
    if (cat == null) return null;
    if (cat is Map) {
      final idVal = cat['id'] ?? cat['Id'] ?? cat['ID'];
      if (idVal == null) return null;
      if (idVal is int) return idVal;
      return int.tryParse(idVal.toString());
    }
    try {
      final dynamic maybeId = cat.id;
      if (maybeId == null) return null;
      if (maybeId is int) return maybeId;
      return int.tryParse(maybeId.toString());
    } catch (_) {
      return null;
    }
  }
}

class _CategoryCard extends StatelessWidget {
  final dynamic category;
  final VoidCallback onPlay;

  const _CategoryCard({
    required this.category,
    required this.onPlay,
  });

  String _safeString(dynamic v) {
    try {
      if (v == null) return '';
      return v.toString();
    } catch (_) {
      return '';
    }
  }

  String _getName() {
    if (category == null) return '';
    if (category is Map) {
      return _safeString(category['name'] ?? category['title'] ?? category['label']);
    }
    try {
      final dynamic n = category.name ?? category.title ?? category.label;
      return _safeString(n);
    } catch (_) {
      return _safeString(category.toString());
    }
  }

  String _getDescription() {
    if (category == null) return '';
    if (category is Map) {
      return _safeString(
          category['description'] ??
              category['desc'] ??
              category['subtitle'] ??
              category['Description'] ??
              category['Desc']
      );
    }
    try {
      final dynamic d = category.description ??
          category.desc ??
          category.subtitle;
      return _safeString(d);
    } catch (_) {
      return '';
    }
  }

  String _truncate(String text, {int maxLen = 45}) {
    if (text.isEmpty) return text;
    if (text.length <= maxLen) return text;
    return '${text.substring(0, maxLen)}...';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final name = _getName();
    final description = _getDescription();
    final displayDescription = _truncate(description, maxLen: 45);

    return SizedBox(
      width: 240,
      height: 160,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: colorScheme.surface,
        elevation: 0,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header section with avatar and text - FIXED HEIGHT
              SizedBox(
                height: 70,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: AppColors.primary.withOpacity(0.12),
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : '?',
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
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
                            name.isNotEmpty ? name : 'Sans titre',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Flexible(
                            child: Text(
                              displayDescription.isEmpty
                                  ? 'Aucune description'
                                  : displayDescription,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onSurface.withOpacity(0.65),
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Play button - FIXED HEIGHT
              SizedBox(
                height: 44,
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    padding: EdgeInsets.zero,
                    elevation: 0,
                  ),
                  onPressed: onPlay,
                  child: const Text(
                    'Jouer maintenant',
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}