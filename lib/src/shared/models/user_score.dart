// lib/src/shared/models/user_score.dart
import 'user.dart';
import 'quiz.dart';

class UserScore {
  final int? id;
  final User? user;
  final Quiz? quiz;
  final int? score;
  final int? maxScore;
  final double? percentage;
  final String? createdAt;

  UserScore({this.id, this.user, this.quiz, this.score, this.maxScore, this.percentage, this.createdAt});

  factory UserScore.fromJson(Map<String, dynamic> json) => UserScore(
    id: json['id'] == null ? null : int.parse(json['id'].toString()),
    user: json['user'] != null ? User.fromJson(Map<String, dynamic>.from(json['user'])) : null,
    quiz: json['quiz'] != null ? Quiz.fromJson(Map<String, dynamic>.from(json['quiz'])) : null,
    score: json['score'] == null ? null : int.parse(json['score'].toString()),
    maxScore: json['maxScore'] == null ? null : int.parse(json['maxScore'].toString()),
    percentage: json['percentage'] == null ? null : (json['percentage'] as num).toDouble(),
    createdAt: json['createdAt'] as String?,
  );
}