// lib/src/shared/models/play_quiz.dart
class AnswerDto {
  final int questionId;
  final String answer;
  AnswerDto({required this.questionId, required this.answer});
  Map<String, dynamic> toJson() => {'questionId': questionId, 'answer': answer};
}

class PlayQuizRequest {
  final List<AnswerDto> answers;
  PlayQuizRequest({required this.answers});
  Map<String, dynamic> toJson() => {'answers': answers.map((a) => a.toJson()).toList()};
}

class PlayQuizDetail {
  final int questionId;
  final bool correct;
  final String? submittedAnswer;
  final String? correctAnswer;
  final String? explanation;

  PlayQuizDetail({
    required this.questionId,
    required this.correct,
    this.submittedAnswer,
    this.correctAnswer,
    this.explanation,
  });

  factory PlayQuizDetail.fromJson(Map<String, dynamic> json) => PlayQuizDetail(
    questionId: json['questionId'] is int ? json['questionId'] : int.parse(json['questionId'].toString()),
    correct: json['correct'] as bool,
    submittedAnswer: json['submittedAnswer'] as String?,
    correctAnswer: json['correctAnswer'] as String?,
    explanation: json['explanation'] as String?,
  );
}

class PlayQuizResponse {
  final int? quizId;
  final int? userId;
  final int? score;
  final int? maxScore;
  final double? percentage;
  final List<PlayQuizDetail>? details;

  PlayQuizResponse({this.quizId, this.userId, this.score, this.maxScore, this.percentage, this.details});

  factory PlayQuizResponse.fromJson(Map<String, dynamic> json) => PlayQuizResponse(
    quizId: json['quizId'] == null ? null : int.parse(json['quizId'].toString()),
    userId: json['userId'] == null ? null : int.parse(json['userId'].toString()),
    score: json['score'] == null ? null : int.parse(json['score'].toString()),
    maxScore: json['maxScore'] == null ? null : int.parse(json['maxScore'].toString()),
    percentage: json['percentage'] == null ? null : (json['percentage'] as num).toDouble(),
    details: json['details'] != null ? (json['details'] as List).map((e) => PlayQuizDetail.fromJson(Map<String, dynamic>.from(e))).toList() : null,
  );
}