// lib/src/shared/repositories/score_repository.dart
import '../api/api_client.dart';
import '../models/user_score.dart';

class ScoreRepository {
  final ApiClient client;
  ScoreRepository(this.client);

  Future<List<UserScore>> topScores(int quizId, {int limit = 10}) async {
    final res = await client.get('/api/quizzes/$quizId/top-scores', query: {'limit': limit});
    if (res is List) return res.map((e) => UserScore.fromJson(Map<String, dynamic>.from(e))).toList();
    return [];
  }

  Future<List<UserScore>> getUserScores(int userId) async {
    final res = await client.get('/api/users/$userId/scores');
    if (res is List) return res.map((e) => UserScore.fromJson(Map<String, dynamic>.from(e))).toList();
    return [];
  }
}