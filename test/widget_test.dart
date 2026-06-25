import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:quiz_testui/data/quiz_data.dart';
import 'package:quiz_testui/providers/quiz_provider.dart';
import 'package:quiz_testui/screens/quiz_screen.dart';

void main() {
  testWidgets('Quiz screen loads successfully', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => QuizProvider(questions: quizQuestions),
        child: const MaterialApp(
          debugShowCheckedModeBanner: false,
          home: QuizScreen(),
        ),
      ),
    );

    await tester.pump();

    expect(find.text('Quiz'), findsOneWidget);
    expect(find.textContaining('Time Left'), findsOneWidget);
    expect(find.text('Options'), findsOneWidget);
    expect(find.text('Submit'), findsOneWidget);
  });
}
