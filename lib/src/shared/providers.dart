// lib/src/shared/providers.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'api/api_client.dart';
import 'repositories/category_repository.dart';
import 'repositories/quiz_repository.dart';
import 'repositories/question_repository.dart';
import 'repositories/score_repository.dart';
import 'models/category.dart';
import 'models/quiz.dart';
import 'models/question.dart';


// ApiClient provider (uses dotenv-safe ApiClient.fromEnv)
final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient.fromEnv();
});

// Repositories
final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return CategoryRepository(client);
});

final quizRepositoryProvider = Provider<QuizRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return QuizRepository(client);
});

final questionRepositoryProvider = Provider<QuestionRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return QuestionRepository(client);
});

final scoreRepositoryProvider = Provider<ScoreRepository>((ref) {
  final client = ref.watch(apiClientProvider);
  return ScoreRepository(client);
});

// Async data providers used by UI

// Categories list
final categoriesListProvider = FutureProvider.autoDispose<List<Category>>((ref) {
  final repo = ref.read(categoryRepositoryProvider);
  return repo.list();
});

// All quizzes list (unfiltered)
final quizzesListProvider = FutureProvider.autoDispose<List<Quiz>>((ref) async {
  final repo = ref.read(quizRepositoryProvider);
  return repo.list();
});

// Questions by quiz (quizId)
final questionsByQuizProvider =
FutureProvider.family.autoDispose<List<Question>, int>((ref, quizId) {
  final repo = ref.read(questionRepositoryProvider);
  // ignore: avoid_print
  print('questionsByQuizProvider: loading questions for quizId=$quizId');
  return repo.listByQuiz(quizId);
});

// Quizzes filtered by categoryId
final quizzesByCategoryProvider =
FutureProvider.family.autoDispose<List<Quiz>, int>((ref, categoryId) {
  final repo = ref.read(quizRepositoryProvider);
  // debug
  // ignore: avoid_print
  print('quizzesByCategoryProvider: loading for categoryId=$categoryId');
  return repo.list(categoryId: categoryId);
});