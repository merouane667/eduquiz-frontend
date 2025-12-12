// lib/src/shared/repositories/category_repository.dart
import '../api/api_client.dart';
import '../models/category.dart';

class CategoryRepository {
  final ApiClient client;
  CategoryRepository(this.client);

  Future<List<Category>> list() async {
    final res = await client.get('/api/categories');
    if (res is List) return res.map((e) => Category.fromJson(Map<String, dynamic>.from(e))).toList();
    return [];
  }

  Future<Category> getById(int id) async {
    final res = await client.get('/api/categories/$id');
    return Category.fromJson(Map<String, dynamic>.from(res));
  }
}