// lib/src/features/quiz/quiz_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../shared/providers.dart';
import '../../shared/theme/app_theme.dart';
import '../../shared/models/play_quiz.dart';
import '../../shared/models/question.dart';

class QuizPage extends ConsumerStatefulWidget {
  final String quizId;
  const QuizPage({required this.quizId, super.key});

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  int _currentIndex = 0;
  Timer? _timer;
  int _remaining = 15;
  bool _submitting = false;

  // Map<questionId, answerLetter>
  final Map<int, String> _selectedAnswers = {};

  void _startTimer() {
    _timer?.cancel();
    _remaining = 15;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) {
          _remaining--;
        } else {
          _onTimeout();
        }
      });
    });
  }

  void _onTimeout() {
    // Mark unanswered as empty string and advance
    final q = _currentQuestion();
    if (q != null) _selectedAnswers[q.id ?? 0] = '';
    _next();
  }

  Question? _currentQuestion() {
    final quizIdInt = int.tryParse(widget.quizId) ?? 0;
    final async = ref.read(questionsByQuizProvider(quizIdInt));
    if (async is AsyncValue<List<Question>>) {
      // We can't synchronously read AsyncValue.data here safely; return null and rely on build to handle.
    }
    // Will be accessed when in data branch of the consumer
    return null;
  }

  void _selectOption(int questionId, String letter) {
    // Record answer for questionId then go to next question
    _selectedAnswers[questionId] = letter;
    _next();
  }

  void _next() {
    _timer?.cancel();
    setState(() {
      _remaining = 15;
      _currentIndex++;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<bool> _onWillPop() async {
    final res = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Quitter le quiz?'),
        content: const Text('Êtes-vous sûr de vouloir quitter le quiz? Votre progression sera perdue.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Rester')),
          TextButton(onPressed: () => Navigator.of(ctx).pop(true), child: const Text('Quitter')),
        ],
      ),
    );
    return res == true;
  }

  Future<void> _submitAnswers(int quizId, List<Question> questions) async {
    if (_submitting) return;
    setState(() => _submitting = true);

    // Build answers payload expected by your API:
    final answersPayload = questions.map((q) {
      final ans = _selectedAnswers[q.id] ?? '';
      return {
        'questionId': q.id,
        'answer': ans, // '' for unanswered, or 'A'/'B'/'C'/'D'
      };
    }).toList();

    try {
      final api = ref.read(apiClientProvider);
      final res = await api.post('/api/quizzes/$quizId/play', body: {'answers': answersPayload});
      // res is expected to be the PlayQuizResponse JSON
      if (res is Map<String, dynamic>) {
        // navigate to result and pass the response map as extra
        GoRouter.of(context).go('/result', extra: res);
      } else {
        // If response is dynamic but not a map, still navigate with raw
        GoRouter.of(context).go('/result', extra: res);
      }
    } catch (e) {
      // show error and allow retry/back
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Échec de la soumission: $e')));
      // optionally navigate back to home
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  String _optionLetterFromIndex(int i) {
    switch (i) {
      case 0:
        return 'A';
      case 1:
        return 'B';
      case 2:
        return 'C';
      case 3:
        return 'D';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizIdInt = int.tryParse(widget.quizId) ?? 0;
    final questionsAsync = ref.watch(questionsByQuizProvider(quizIdInt));

    return WillPopScope(
      onWillPop: () async {
        final leave = await _onWillPop();
        if (leave) _timer?.cancel();
        return leave;
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: SafeArea(
          child: questionsAsync.when(
            data: (questions) {
              if (questions.isEmpty) return const Center(child: Text('Aucune question'));
              // If we've progressed past the last question, submit the answers
              if (_currentIndex >= questions.length) {
                // Submit once and show a loader while submitting
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _submitAnswers(quizIdInt, questions);
                });
                return const Center(child: CircularProgressIndicator());
              }

              // start timer on first build of a question
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (_timer == null || !_timer!.isActive) _startTimer();
              });

              final q = questions[_currentIndex];
              final options = <MapEntry<String, String>>[];
              if (q.optionA != null) options.add(MapEntry('A', q.optionA!));
              if (q.optionB != null) options.add(MapEntry('B', q.optionB!));
              if (q.optionC != null) options.add(MapEntry('C', q.optionC!));
              if (q.optionD != null) options.add(MapEntry('D', q.optionD!));

              final selectedForThis = _selectedAnswers[q.id] ?? '';

              return Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(children: [
                      Expanded(child: LinearProgressIndicator(value: (_currentIndex + 1) / questions.length)),
                      const SizedBox(width: 12),
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primary,
                        child: Text('$_remaining', style: const TextStyle(color: Colors.white)),
                      ),
                    ]),
                    const SizedBox(height: 16),
                    Text(q.text ?? '', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 12),
                    ...options.asMap().entries.map((entry) {
                      final i = entry.key;
                      final letter = entry.value.key;
                      final text = entry.value.value;
                      final isSelected = selectedForThis == letter;
                      return Card(
                        color: isSelected ? AppColors.primary.withOpacity(0.12) : null,
                        child: ListTile(
                          title: Text(text),
                          trailing: isSelected ? const Icon(Icons.check_circle, color: AppColors.primary) : null,
                          onTap: () {
                            // stop and restart timer for next question
                            _timer?.cancel();
                            // save answer and proceed
                            _selectedAnswers[q.id ?? 0] = letter;
                            // slight delay so the user sees selection feedback
                            Future.delayed(const Duration(milliseconds: 150), () {
                              if (!mounted) return;
                              _next();
                            });
                          },
                        ),
                      );
                    }).toList(),
                    const Spacer(),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Question ${_currentIndex + 1} sur ${questions.length}'),
                        TextButton(
                          onPressed: () {
                            // allow user to skip question manually
                            _timer?.cancel();
                            _selectedAnswers[q.id ?? 0] = '';
                            _next();
                          },
                          child: const Text('Passer'),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (e, st) {
              return Center(child: Text('Échec du chargement des questions: $e'));
            },
          ),
        ),
      ),
    );
  }
}