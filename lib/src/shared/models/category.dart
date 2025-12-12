// lib/src/shared/models/category.dart
class Category {
  final int? id;
  final String? name;
  final String? description;

  Category({this.id, this.name, this.description});

  factory Category.fromJson(Map<String, dynamic> json) => Category(
    id: json['id'] == null ? null : (json['id'] is int ? json['id'] : int.parse(json['id'].toString())),
    name: json['name'] as String?,
    description: json['description'] as String?,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (name != null) 'name': name,
    if (description != null) 'description': description,
  };
}