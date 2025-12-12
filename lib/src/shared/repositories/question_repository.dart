// lib/src/shared/repositories/question_repository.dart
import '../api/api_client.dart';
import '../models/question.dart';

class QuestionRepository {
  final ApiClient client;
  QuestionRepository(this.client);

  /// GET /api/quizzes/{quizId}/questions
  Future<List<Question>> listByQuiz(int quizId) async {
    final res = await client.get('/api/quizzes/$quizId/questions');
    if (res is List) {
      return res.map((e) => Question.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  /// GET /api/questions/{id}
  Future<Question> get(int id) async {
    final res = await client.get('/api/questions/$id');
    return Question.fromJson(Map<String, dynamic>.from(res));
  }

  /// POST /api/quizzes/{quizId}/questions
  Future<Question> create(int quizId, Map<String, dynamic> payload) async {
    final res = await client.post('/api/quizzes/$quizId/questions', body: payload);
    return Question.fromJson(Map<String, dynamic>.from(res));
  }

  /// PUT /api/questions/{id}
  Future<Question> update(int id, Map<String, dynamic> payload) async {
    final res = await client.put('/api/questions/$id', body: payload);
    return Question.fromJson(Map<String, dynamic>.from(res));
  }

  /// DELETE /api/questions/{id}
  Future<void> delete(int id) async {
    await client.delete('/api/questions/$id');
  }
}