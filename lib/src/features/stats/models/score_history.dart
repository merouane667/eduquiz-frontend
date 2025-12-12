// lib/src/features/stats/models/score_history.dart

class ScoreCategory {
  final int? id;
  final String? name;

  ScoreCategory({this.id, this.name});

  factory ScoreCategory.fromJson(Map<String, dynamic> json) {
    return ScoreCategory(
      id: json['id'] as int?,
      name: json['name'] as String?,
    );
  }
}

class ScoreQuestion {
  final int? id;
  final String? text;
  final String? answerA;
  final String? answerB;
  final String? answerC;
  final String? answerD;
  final String? correctAnswer;
  final String? explanation;

  ScoreQuestion({
    this.id,
    this.text,
    this.answerA,
    this.answerB,
    this.answerC,
    this.answerD,
    this.correctAnswer,
    this.explanation,
  });

  factory ScoreQuestion.fromJson(Map<String, dynamic> json) {
    return ScoreQuestion(
      id: json['id'] as int?,
      text: json['text'] as String?,
      answerA: json['answerA'] as String?,
      answerB: json['answerB'] as String?,
      answerC: json['answerC'] as String?,
      answerD: json['answerD'] as String?,
      correctAnswer: json['correctAnswer'] as String?,
      explanation: json['explanation'] as String?,
    );
  }
}

class ScoreComment {
  final int? id;
  final String? text;
  final String? createdAt;

  ScoreComment({this.id, this.text, this.createdAt});

  factory ScoreComment.fromJson(Map<String, dynamic> json) {
    return ScoreComment(
      id: json['id'] as int?,
      text: json['text'] as String?,
      createdAt: json['createdAt'] as String?,
    );
  }
}

class ScoreRating {
  final int? id;
  final int? value;

  ScoreRating({this.id, this.value});

  factory ScoreRating.fromJson(Map<String, dynamic> json) {
    return ScoreRating(
      id: json['id'] as int?,
      value: json['value'] as int?,
    );
  }
}

class ScoreQuiz {
  final int? id;
  final String? title;
  final String? description;
  final ScoreCategory? category;
  final List<ScoreQuestion> questions;
  final List<ScoreComment> comments;
  final List<ScoreRating> ratings;
  final String? createdAt;

  ScoreQuiz({
    this.id,
    this.title,
    this.description,
    this.category,
    this.questions = const [],
    this.comments = const [],
    this.ratings = const [],
    this.createdAt,
  });

  factory ScoreQuiz.fromJson(Map<String, dynamic> json) {
    return ScoreQuiz(
      id: json['id'] as int?,
      title: json['title'] as String?,
      description: json['description'] as String?,
      category: json['category'] != null
          ? ScoreCategory.fromJson(json['category'] as Map<String, dynamic>)
          : null,
      questions: (json['questions'] as List<dynamic>?)
              ?.map((q) => ScoreQuestion.fromJson(q as Map<String, dynamic>))
              .toList() ??
          [],
      comments: (json['comments'] as List<dynamic>?)
              ?.map((c) => ScoreComment.fromJson(c as Map<String, dynamic>))
              .toList() ??
          [],
      ratings: (json['ratings'] as List<dynamic>?)
              ?.map((r) => ScoreRating.fromJson(r as Map<String, dynamic>))
              .toList() ??
          [],
      createdAt: json['createdAt'] as String?,
    );
  }
}

class ScoreUser {
  final int? id;
  final String? username;
  final String? email;
  final String? avatarUrl;
  final int? scoreTotal;
  final String? level;

  ScoreUser({
    this.id,
    this.username,
    this.email,
    this.avatarUrl,
    this.scoreTotal,
    this.level,
  });

  factory ScoreUser.fromJson(Map<String, dynamic> json) {
    return ScoreUser(
      id: json['id'] as int?,
      username: json['username'] as String?,
      email: json['email'] as String?,
      avatarUrl: json['avatarUrl'] as String?,
      scoreTotal: json['scoreTotal'] as int?,
      level: json['level'] as String?,
    );
  }
}

class ScoreHistory {
  final int? id;
  final ScoreUser? user;
  final ScoreQuiz? quiz;
  final int? score;
  final int? maxScore;
  final double? percentage;
  final String? createdAt;

  ScoreHistory({
    this.id,
    this.user,
    this.quiz,
    this.score,
    this.maxScore,
    this.percentage,
    this.createdAt,
  });

  factory ScoreHistory.fromJson(Map<String, dynamic> json) {
    return ScoreHistory(
      id: json['id'] as int?,
      user: json['user'] != null
          ? ScoreUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
      quiz: json['quiz'] != null
          ? ScoreQuiz.fromJson(json['quiz'] as Map<String, dynamic>)
          : null,
      score: json['score'] as int?,
      maxScore: json['maxScore'] as int?,
      percentage: (json['percentage'] as num?)?.toDouble(),
      createdAt: json['createdAt'] as String?,
    );
  }

  DateTime? get createdAtDateTime {
    if (createdAt == null) return null;
    try {
      return DateTime.parse(createdAt!);
    } catch (_) {
      return null;
    }
  }
}
