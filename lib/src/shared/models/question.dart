// lib/src/shared/models/question.dart
import 'quiz.dart';

class Question {
  final int? id;
  final Quiz? quiz;
  final String? text;
  final String? optionA;
  final String? optionB;
  final String? optionC;
  final String? optionD;
  final String? correctAnswer;
  final String? explanation;

  Question({
    this.id,
    this.quiz,
    this.text,
    this.optionA,
    this.optionB,
    this.optionC,
    this.optionD,
    this.correctAnswer,
    this.explanation,
  });

  factory Question.fromJson(Map<String, dynamic> json) => Question(
    id: json['id'] == null ? null : (json['id'] is int ? json['id'] : int.parse(json['id'].toString())),
    quiz: json['quiz'] != null ? Quiz.fromJson(Map<String, dynamic>.from(json['quiz'])) : null,
    text: json['text'] as String?,
    optionA: json['optionA'] as String?,
    optionB: json['optionB'] as String?,
    optionC: json['optionC'] as String?,
    optionD: json['optionD'] as String?,
    correctAnswer: json['correctAnswer'] as String?,
    explanation: json['explanation'] as String?,
  );

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    if (quiz != null) 'quiz': quiz!.toJson(),
    if (text != null) 'text': text,
    if (optionA != null) 'optionA': optionA,
    if (optionB != null) 'optionB': optionB,
    if (optionC != null) 'optionC': optionC,
    if (optionD != null) 'optionD': optionD,
    if (correctAnswer != null) 'correctAnswer': correctAnswer,
    if (explanation != null) 'explanation': explanation,
  };
}