// lib/src/shared/repositories/quiz_repository.dart
import '../api/api_client.dart';
import '../models/quiz.dart';
import '../models/play_quiz.dart';

class QuizRepository {
  final ApiClient client;
  QuizRepository(this.client);

  Future<List<Quiz>> list({int? categoryId, String? difficulty}) async {
    final query = <String, dynamic>{};
    if (categoryId != null) query['categoryId'] = categoryId;
    if (difficulty != null) query['difficulty'] = difficulty;
    // debug
    // ignore: avoid_print
    print('QuizRepository.list: GET /api/quizzes query=$query');
    final res = await client.get('/api/quizzes', query: query.isEmpty ? null : query);
    if (res is List) return res.map((e) => Quiz.fromJson(Map<String, dynamic>.from(e))).toList();
    return [];
  }

  Future<Quiz> get(int id) async {
    final res = await client.get('/api/quizzes/$id');
    return Quiz.fromJson(Map<String, dynamic>.from(res));
  }

  Future<Quiz> create(Map<String, dynamic> payload) async {
    final res = await client.post('/api/quizzes', body: payload);
    return Quiz.fromJson(Map<String, dynamic>.from(res));
  }

  Future<PlayQuizResponse> play(int quizId, PlayQuizRequest request) async {
    final res = await client.post('/api/quizzes/$quizId/play', body: request.toJson());
    return PlayQuizResponse.fromJson(Map<String, dynamic>.from(res));
  }
}