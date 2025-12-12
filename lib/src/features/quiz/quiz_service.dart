// lib/src/features/quiz/quiz_service.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../shared/repositories/api_client.dart';
import '../../shared/repositories/api_config.dart';
import '../../models/models.dart';

final quizServiceProvider = Provider<QuizService>((ref) {
  final client = ref.watch(apiClientProvider);
  return QuizService(client: client);
});

class QuizService {
  final ApiClient client;
  QuizService({required this.client});

  Future<List<Quiz>> getQuizzes() async {
    final res = await client.get('/api/quizzes');
    if (res.statusCode == 200) {
      final list = (res.data as List).map((e) => Quiz.fromJson(Map<String, dynamic>.from(e))).toList();
      return list;
    }
    return [];
  }

  Future<Quiz> getQuiz(String id) async {
    final res = await client.get('/api/quizzes/$id');
    if (res.statusCode == 200) {
      return Quiz.fromJson(Map<String, dynamic>.from(res.data));
    }
    throw Exception('Quiz introuvable');
  }

  Future<List<Question>> getQuestions(String quizId) async {
    final res = await client.get('/api/quizzes/$quizId/questions');
    if (res.statusCode == 200) {
      return (res.data as List).map((e) => Question.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<Score> play(String quizId, Map<String, dynamic> payload) async {
    final res = await client.post('/api/quizzes/$quizId/play', data: payload);
    if (res.statusCode == 200 || res.statusCode == 201) {
      return Score.fromJson(Map<String, dynamic>.from(res.data));
    }
    throw Exception('Play a échoué');
  }

  Future<List<Score>> topScores(String quizId) async {
    final res = await client.get('/api/quizzes/$quizId/top-scores');
    if (res.statusCode == 200) {
      return (res.data as List).map((e) => Score.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }

  Future<List<Score>> userScores(String userId) async {
    final res = await client.get('/api/users/$userId/scores');
    if (res.statusCode == 200) {
      return (res.data as List).map((e) => Score.fromJson(Map<String, dynamic>.from(e))).toList();
    }
    return [];
  }
}