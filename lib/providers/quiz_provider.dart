import 'dart:async';

import 'package:flutter/material.dart';

import '../models/quiz_question.dart';

class QuizProvider extends ChangeNotifier {
  QuizProvider({
    required List<QuizQuestion> questions,
  }) : _questions = questions;

  final List<QuizQuestion> _questions;

  int _currentQuestionIndex = 0;
  int _remainingSeconds = 50 * 60;

  Timer? _timer;

  final Map<int, int> _selectedAnswers = {};
  final Set<int> _reviewQuestions = {};
  final Set<int> _visitedQuestions = {0};
  final Set<int> _submittedQuestions = {};

  bool _quizCompleted = false;

  List<QuizQuestion> get questions => _questions;

  int get currentQuestionIndex => _currentQuestionIndex;

  QuizQuestion get currentQuestion => _questions[_currentQuestionIndex];

  int get totalQuestions => _questions.length;

  int get remainingSeconds => _remainingSeconds;

  bool get quizCompleted => _quizCompleted;

  int? get selectedAnswer =>
      _selectedAnswers[_currentQuestionIndex];

  bool get hasSelectedAnswer =>
      _selectedAnswers.containsKey(_currentQuestionIndex);

  bool get isCurrentQuestionSubmitted =>
      _submittedQuestions.contains(_currentQuestionIndex);

  bool get isMarkedForReview =>
      _reviewQuestions.contains(_currentQuestionIndex);

  int get attemptedCount => _selectedAnswers.length;

  int get reviewCount => _reviewQuestions.length;

  int get visitedCount => _visitedQuestions.length;

  int get notVisitedCount =>
      totalQuestions - _visitedQuestions.length;

  int get notAnsweredCount {
    return _visitedQuestions
        .where((index) => !_selectedAnswers.containsKey(index))
        .length;
  }

  double get progress {
    if (totalQuestions == 0) return 0;
    return attemptedCount / totalQuestions;
  }

  String get formattedTime {
    final minutes = _remainingSeconds ~/ 60;
    final seconds = _remainingSeconds % 60;

    return '${minutes.toString().padLeft(2, '0')} : '
        '${seconds.toString().padLeft(2, '0')}';
  }

  bool get isCurrentAnswerCorrect {
    final selectedIndex =
        _selectedAnswers[_currentQuestionIndex];

    if (selectedIndex == null) return false;

    return selectedIndex ==
        currentQuestion.correctAnswerIndex;
  }

  int get score {
    int totalScore = 0;

    for (final entry in _selectedAnswers.entries) {
      if (entry.value ==
          _questions[entry.key].correctAnswerIndex) {
        totalScore++;
      }
    }

    return totalScore;
  }

  void startTimer() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (timer) {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
          notifyListeners();
        } else {
          timer.cancel();
          submitQuiz();
        }
      },
    );
  }

  void selectAnswer(int optionIndex) {
    if (isCurrentQuestionSubmitted) return;

    _selectedAnswers[_currentQuestionIndex] =
        optionIndex;

    notifyListeners();
  }

  void submitCurrentAnswer() {
    if (!hasSelectedAnswer) return;

    _submittedQuestions.add(_currentQuestionIndex);

    notifyListeners();
  }

  void toggleMarkForReview() {
    if (_reviewQuestions.contains(
      _currentQuestionIndex,
    )) {
      _reviewQuestions.remove(_currentQuestionIndex);
    } else {
      _reviewQuestions.add(_currentQuestionIndex);
    }

    notifyListeners();
  }

  void nextQuestion() {
    if (_currentQuestionIndex >= totalQuestions - 1) {
      return;
    }

    _currentQuestionIndex++;
    _visitedQuestions.add(_currentQuestionIndex);

    notifyListeners();
  }

  void previousQuestion() {
    if (_currentQuestionIndex <= 0) return;

    _currentQuestionIndex--;
    _visitedQuestions.add(_currentQuestionIndex);

    notifyListeners();
  }

  void goToQuestion(int index) {
    if (index < 0 || index >= totalQuestions) return;

    _currentQuestionIndex = index;
    _visitedQuestions.add(index);

    notifyListeners();
  }

  bool isQuestionAttempted(int index) {
    return _selectedAnswers.containsKey(index);
  }

  bool isQuestionReviewed(int index) {
    return _reviewQuestions.contains(index);
  }

  bool isQuestionVisited(int index) {
    return _visitedQuestions.contains(index);
  }

  bool isQuestionSubmitted(int index) {
    return _submittedQuestions.contains(index);
  }

  int? selectedAnswerForQuestion(int index) {
    return _selectedAnswers[index];
  }

  void submitQuiz() {
    _timer?.cancel();
    _quizCompleted = true;
    notifyListeners();
  }

  void resetQuiz() {
    _timer?.cancel();

    _currentQuestionIndex = 0;
    _remainingSeconds = 50 * 60;
    _selectedAnswers.clear();
    _reviewQuestions.clear();
    _visitedQuestions
      ..clear()
      ..add(0);
    _submittedQuestions.clear();
    _quizCompleted = false;

    startTimer();
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}