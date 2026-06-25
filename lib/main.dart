import 'package:flutter/material.dart';

import 'screens/start_screen.dart';

void main() {
  runApp(const QuizApp());
}

class QuizApp extends StatelessWidget {
  const QuizApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'General Knowledge Quiz',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF5F7F9),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF006D96),
        ),
      ),
      home: const StartScreen(),
    );
  }
}