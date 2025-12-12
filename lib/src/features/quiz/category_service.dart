// lib/src/features/home/category_service.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/repositories/api_client.dart';
import '../../shared/repositories/api_config.dart';
import '../../models/models.dart';

final categoryServiceProvider = Provider<CategoryService>((ref) {
  final client = ref.watch(apiClientProvider);
  return CategoryService(client: client);
});

class CategoryService {
  final ApiClient client;
  CategoryService({required this.client});

  Future<List<Category>> getCategories() async {
    final res = await client.get('/api/categories');
    if (res.statusCode == 200) {
      return (res.data as List).map((e) => Category.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<Category> getCategory(String id) async {
    final res = await client.get('/api/categories/$id');
    if (res.statusCode == 200) {
      return Category.fromJson(Map<String, dynamic>.from(res.data));
    }
    throw Exception("Categorie n'existe pas");
  }
}