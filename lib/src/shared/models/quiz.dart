// lib/src/shared/models/quiz.dart
import 'category.dart';
import 'question.dart';

class Quiz {
  final int? id;
  final String? title;
  final Category? category;
  final String? difficulty;
  final String? createdAt;
  final List<Question>? questions;

  Quiz({this.id, this.title, this.category, this.difficulty, this.createdAt, this.questions});

  factory Quiz.fromJson(Map<String, dynamic> json) => Quiz(
    id: json['id'] == null ? null : (json['id'] is int ? json['id'] : int.parse(json['id'].toString())),
    title: json['title'] as String?,
    category: json['category'] != null ? Category.fromJson(Map<String, dynamic>.from(json['category'])) : null,
    difficulty: json['difficulty'] as String?,
    createdAt: json['createdAt'] as String?,
    questions: json['questions'] != null
        ? (json['questions'] as List).map((e) => Question.fromJson(Map<String, dynamic>.from(e))).toList()
        : null,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (title != null) 'title': title,
    if (category != null) 'category': category!.toJson(),
    if (difficulty != null) 'difficulty': difficulty,
    if (createdAt != null) 'createdAt': createdAt,
    if (questions != null) 'questions': questions!.map((q) => q.toJson()).toList(),
  };
}