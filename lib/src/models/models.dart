// lib/src/models/models.dart
class User {
  final String id;
  final String email;
  final String name;
  final int points;
  final int level;

  User({required this.id, required this.email, required this.name, this.points = 0, this.level = 1});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(id: json['id'].toString(), email: json['email'] ?? '', name: json['name'] ?? '', points: json['points'] ?? 0, level: json['level'] ?? 1);
  }
}

class Category {
  final String id;
  final String name;
  final int quizzes;

  Category({required this.id, required this.name, required this.quizzes});

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(id: json['id'].toString(), name: json['name'] ?? '', quizzes: json['quizzes_count'] ?? 0);
  }
}

class Quiz {
  final String id;
  final String title;
  final String description;
  final int questionsCount;

  Quiz({required this.id, required this.title, this.description = '', this.questionsCount = 0});

  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(id: json['id'].toString(), title: json['title'] ?? '', description: json['description'] ?? '', questionsCount: json['questions_count'] ?? 0);
  }
}

class Question {
  final String id;
  final String text;
  final List<String> choices;
  final int timeLimit;
  final int correctIndex;

  Question({required this.id, required this.text, required this.choices, this.timeLimit = 60, this.correctIndex = 0});

  factory Question.fromJson(Map<String, dynamic> json) {
    return Question(
      id: json['id'].toString(),
      text: json['text'] ?? '',
      choices: List<String>.from(json['choices'] ?? []),
      timeLimit: json['time_limit'] ?? 60,
      correctIndex: json['correct_index'] ?? 0,
    );
  }
}

class Score {
  final String id;
  final int points;
  final double percent;
  final String badge;

  Score({required this.id, required this.points, required this.percent, this.badge = ''});

  factory Score.fromJson(Map<String, dynamic> json) {
    return Score(id: json['id'].toString(), points: json['points'] ?? 0, percent: (json['percent'] ?? 0).toDouble(), badge: json['badge'] ?? '');
  }
}