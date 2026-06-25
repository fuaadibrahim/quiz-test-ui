import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/quiz_data.dart';
import '../providers/quiz_provider.dart';
import 'quiz_screen.dart';

class StartScreen extends StatelessWidget {
  const StartScreen({super.key});

  static const Color primaryColor = Color(0xFF006D96);
  static const Color accentColor = Color(0xFF25C89A);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 500,
              ),
              child: Column(
                children: [
                  Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      color: primaryColor.withValues(alpha: 0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.quiz_rounded,
                      size: 65,
                      color: primaryColor,
                    ),
                  ),

                  const SizedBox(height: 30),

                  const Text(
                    'General Knowledge Quiz',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      height: 1.2,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF202020),
                    ),
                  ),

                  const SizedBox(height: 14),

                  const Text(
                    'Test your knowledge by answering all the questions.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 17,
                      height: 1.5,
                      color: Colors.black54,
                    ),
                  ),

                  const SizedBox(height: 38),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFE4E7EA),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        _QuizInformationRow(
                          icon: Icons.help_outline_rounded,
                          title: 'Questions',
                          value: '${quizQuestions.length}',
                        ),
                        const Divider(height: 30),
                        const _QuizInformationRow(
                          icon: Icons.timer_outlined,
                          title: 'Time Limit',
                          value: '50 Minutes',
                        ),
                        const Divider(height: 30),
                        const _QuizInformationRow(
                          icon: Icons.check_circle_outline_rounded,
                          title: 'Question Type',
                          value: 'Multiple Choice',
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 38),

                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) {
                              return ChangeNotifierProvider(
                                create: (_) {
                                  final quizProvider = QuizProvider(
                                    questions: quizQuestions,
                                  );

                                  quizProvider.startTimer();

                                  return quizProvider;
                                },
                                child: const QuizScreen(),
                              );
                            },
                          ),
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      icon: const Icon(
                        Icons.play_arrow_rounded,
                        size: 30,
                      ),
                      label: const Text(
                        'Start Quiz',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 18),

                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.lightbulb_outline_rounded,
                        size: 19,
                        color: accentColor,
                      ),
                      SizedBox(width: 7),
                      Flexible(
                        child: Text(
                          'Select one answer for each question',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.black54,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _QuizInformationRow extends StatelessWidget {
  const _QuizInformationRow({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  static const Color primaryColor = Color(0xFF006D96);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            color: primaryColor.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: primaryColor,
            size: 25,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black54,
            ),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF202020),
          ),
        ),
      ],
    );
  }
}