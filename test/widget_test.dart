// test/widget_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:edu_quiz_app/src/app.dart'; // importer la classe EduQuizApp directement

void main() {
  testWidgets('app builds', (WidgetTester tester) async {
    await tester.pumpWidget(const EduQuizApp());
    await tester.pumpAndSettle();
    expect(find.text('EduQuiz'), findsOneWidget);
  });
}