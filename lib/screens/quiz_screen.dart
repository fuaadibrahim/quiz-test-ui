import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../providers/quiz_provider.dart';
import 'quiz_result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  bool _openingResultScreen = false;

  static const Color primaryColor = Color(0xFF006D96);
  static const Color correctColor = Color(0xFF4CAF50);
  static const Color wrongColor = Color(0xFFF44336);
  static const Color reviewColor = Color(0xFFFFB300);

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();

    if (quiz.quizCompleted && !_openingResultScreen) {
      _openingResultScreen = true;

      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;

        final quizProvider = context.read<QuizProvider>();

        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) {
              return ChangeNotifierProvider.value(
                value: quizProvider,
                child: const QuizResultScreen(),
              );
            },
          ),
        );

        if (mounted) {
          setState(() {
            _openingResultScreen = false;
          });
        }
      });
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F6F6),
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(112),
        child: _QuizHeader(
          onExit: () => _showExitDialog(context),
          onOpenPalette: () => _openQuestionPalette(context),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 190),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildQuestionInformation(quiz),
              const SizedBox(height: 28),
              _buildQuestionText(quiz),
              const SizedBox(height: 38),
              const Text(
                'Options',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 24),
              _buildOptions(quiz),
              if (quiz.isCurrentQuestionSubmitted) ...[
                const SizedBox(height: 38),
                _buildAnswerFeedback(quiz),
              ],
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'question_palette_button',
        elevation: 8,
        backgroundColor: const Color(0xFF5CE6B0),
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        onPressed: () => _openQuestionPalette(context),
        child: const Icon(Icons.format_list_numbered_rounded, size: 30),
      ),
      bottomNavigationBar: _buildBottomNavigation(quiz),
    );
  }

  Widget _buildQuestionInformation(QuizProvider quiz) {
    return Row(
      children: [
        Text(
          'Q.${quiz.currentQuestionIndex + 1}/${quiz.totalQuestions}',
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w700),
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: quiz.toggleMarkForReview,
          icon: Icon(
            quiz.isMarkedForReview
                ? Icons.star_rounded
                : Icons.star_border_rounded,
            color: reviewColor,
            size: 30,
          ),
          label: Text(
            quiz.isMarkedForReview ? 'Marked for review' : 'Mark for review',
            style: const TextStyle(
              color: reviewColor,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionText(QuizProvider quiz) {
    return Text(
      quiz.currentQuestion.question,
      style: const TextStyle(
        fontSize: 24,
        height: 1.45,
        fontWeight: FontWeight.w700,
      ),
    );
  }

  Widget _buildOptions(QuizProvider quiz) {
    return ListView.separated(
      itemCount: quiz.currentQuestion.options.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      separatorBuilder: (_, _) => const SizedBox(height: 18),
      itemBuilder: (context, index) {
        final option = quiz.currentQuestion.options[index];

        return _OptionCard(
          optionIndex: index,
          option: option,
          selectedAnswer: quiz.selectedAnswer,
          correctAnswerIndex: quiz.currentQuestion.correctAnswerIndex,
          isSubmitted: quiz.isCurrentQuestionSubmitted,
          onTap: () {
            context.read<QuizProvider>().selectAnswer(index);
          },
        );
      },
    );
  }

  Widget _buildAnswerFeedback(QuizProvider quiz) {
    final isCorrect = quiz.isCurrentAnswerCorrect;

    return Column(
      children: [
        const Divider(thickness: 1, color: Color(0xFFDDDDDD)),
        const SizedBox(height: 20),
        Center(
          child: Text(
            isCorrect ? 'Correct Answer' : 'Wrong Answer',
            style: TextStyle(
              color: isCorrect ? correctColor : wrongColor,
              fontSize: 23,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            isCorrect
                ? 'That’s correct! Keep the momentum going.'
                : 'That one slipped, but you’ll get the next!',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 20,
              height: 1.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomNavigation(QuizProvider quiz) {
    final isFirstQuestion = quiz.currentQuestionIndex == 0;
    final isLastQuestion = quiz.currentQuestionIndex == quiz.totalQuestions - 1;

    String primaryButtonText;

    if (!quiz.isCurrentQuestionSubmitted) {
      primaryButtonText = 'Submit';
    } else if (isLastQuestion) {
      primaryButtonText = 'Finish';
    } else {
      primaryButtonText = 'Next';
    }

    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE8E8E8))),
        ),
        child: Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 58,
                child: OutlinedButton(
                  onPressed: isFirstQuestion ? null : quiz.previousQuestion,
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: primaryColor, width: 1.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: const Text(
                    'Previous',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 58,
                child: FilledButton(
                  onPressed: () {
                    _handlePrimaryButton(context, quiz, isLastQuestion);
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: primaryColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                  ),
                  child: Text(
                    primaryButtonText,
                    style: const TextStyle(
                      fontSize: 19,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePrimaryButton(
    BuildContext context,
    QuizProvider quiz,
    bool isLastQuestion,
  ) async {
    if (!quiz.isCurrentQuestionSubmitted) {
      if (!quiz.hasSelectedAnswer) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please select an option before submitting.'),
            behavior: SnackBarBehavior.floating,
          ),
        );

        return;
      }

      quiz.submitCurrentAnswer();
      return;
    }

    if (!isLastQuestion) {
      quiz.nextQuestion();
      return;
    }

    final shouldSubmit = await _showSubmitDialog(context);

    if (shouldSubmit && context.mounted) {
      quiz.submitQuiz();
    }
  }

  void _openQuestionPalette(BuildContext context) {
    final quizProvider = context.read<QuizProvider>();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return ChangeNotifierProvider.value(
          value: quizProvider,
          child: const _QuestionPaletteSheet(),
        );
      },
    );
  }

  Future<bool> _showSubmitDialog(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Submit quiz?'),
              content: const Text(
                'You will not be able to change your answers '
                'after submitting.',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        ) ??
        false;
  }

  Future<void> _showExitDialog(BuildContext context) async {
    final shouldExit =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Exit quiz?'),
              content: const Text('Your current quiz progress will be lost.'),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Exit'),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldExit || !context.mounted) return;

    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      SystemNavigator.pop();
    }
  }
}

class _QuizHeader extends StatelessWidget {
  const _QuizHeader({required this.onExit, required this.onOpenPalette});

  final VoidCallback onExit;
  final VoidCallback onOpenPalette;

  static const Color primaryColor = Color(0xFF006D96);

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();
    final percentage = quiz.progress * 100;

    return Material(
      elevation: 1,
      color: Colors.white,
      child: SafeArea(
        child: SizedBox(
          height: 96,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Row(
              children: [
                IconButton(
                  tooltip: 'Exit quiz',
                  onPressed: onExit,
                  icon: const Icon(Icons.logout_rounded, size: 31),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quiz',
                        style: TextStyle(
                          fontSize: 23,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Time Left ${quiz.formattedTime}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  width: 62,
                  height: 62,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      SizedBox(
                        width: 58,
                        height: 58,
                        child: CircularProgressIndicator(
                          value: quiz.progress,
                          strokeWidth: 5,
                          backgroundColor: const Color(0xFFE7E8F3),
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            Color(0xFF25C89A),
                          ),
                        ),
                      ),
                      Text(
                        '${percentage.toStringAsFixed(1)}%',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                IconButton(
                  tooltip: 'Questions',
                  onPressed: onOpenPalette,
                  icon: const Icon(
                    Icons.menu_rounded,
                    size: 34,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({
    required this.optionIndex,
    required this.option,
    required this.selectedAnswer,
    required this.correctAnswerIndex,
    required this.isSubmitted,
    required this.onTap,
  });

  final int optionIndex;
  final String option;
  final int? selectedAnswer;
  final int correctAnswerIndex;
  final bool isSubmitted;
  final VoidCallback onTap;

  static const Color primaryColor = Color(0xFF006D96);
  static const Color correctColor = Color(0xFF4CAF50);
  static const Color wrongColor = Color(0xFFF44336);

  @override
  Widget build(BuildContext context) {
    final isSelected = selectedAnswer == optionIndex;
    final isCorrectOption = optionIndex == correctAnswerIndex;

    Color backgroundColor = Colors.white;
    Color borderColor = const Color(0xFFDDDDDD);
    Color textColor = const Color(0xFF252525);

    if (isSubmitted) {
      if (isCorrectOption) {
        backgroundColor = correctColor;
        borderColor = correctColor;
        textColor = Colors.white;
      } else if (isSelected) {
        backgroundColor = wrongColor;
        borderColor = wrongColor;
        textColor = Colors.white;
      }
    } else if (isSelected) {
      backgroundColor = const Color(0xFFE7F4F9);
      borderColor = primaryColor;
    }

    final optionLetter = String.fromCharCode(97 + optionIndex);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isSubmitted ? null : onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 86),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 22),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor, width: isSelected ? 2 : 1.3),
          ),
          child: RichText(
            text: TextSpan(
              style: TextStyle(color: textColor, fontSize: 19, height: 1.45),
              children: [
                TextSpan(
                  text: '$optionLetter) ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: option,
                  style: const TextStyle(fontWeight: FontWeight.w400),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionPaletteSheet extends StatelessWidget {
  const _QuestionPaletteSheet();

  static const Color primaryColor = Color(0xFF006D96);
  static const Color wrongColor = Color(0xFFF44336);
  static const Color reviewColor = Color(0xFFFFB300);

  @override
  Widget build(BuildContext context) {
    final quiz = context.watch<QuizProvider>();

    return FractionallySizedBox(
      heightFactor: 0.78,
      child: Container(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          children: [
            Container(
              width: 48,
              height: 5,
              decoration: BoxDecoration(
                color: const Color(0xFFD6D6D6),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 18),
            const Text(
              'Questions',
              style: TextStyle(fontSize: 23, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 30),
            _buildLegend(quiz),
            const SizedBox(height: 30),
            Expanded(
              child: GridView.builder(
                itemCount: quiz.totalQuestions,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 5,
                  mainAxisSpacing: 22,
                  crossAxisSpacing: 22,
                ),
                itemBuilder: (context, index) {
                  return _buildQuestionButton(context, quiz, index);
                },
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              height: 58,
              child: FilledButton(
                onPressed: () async {
                  final shouldSubmit = await _confirmFinalSubmission(context);

                  if (!shouldSubmit || !context.mounted) {
                    return;
                  }

                  Navigator.pop(context);
                  quiz.submitQuiz();
                },
                style: FilledButton.styleFrom(
                  backgroundColor: primaryColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(22),
                  ),
                ),
                child: const Text(
                  'Submit Quiz',
                  style: TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(QuizProvider quiz) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _LegendItem(
                color: primaryColor,
                count: quiz.attemptedCount,
                label: 'Attempted',
              ),
            ),
            Expanded(
              child: _LegendItem(
                color: wrongColor,
                count: quiz.notAnsweredCount,
                label: 'Not Answered',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _LegendItem(
                color: Colors.white,
                borderColor: Colors.black,
                count: quiz.notVisitedCount,
                label: 'Not Visited',
              ),
            ),
            Expanded(
              child: _LegendItem(
                color: reviewColor,
                count: quiz.reviewCount,
                label: 'Review',
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuestionButton(
    BuildContext context,
    QuizProvider quiz,
    int index,
  ) {
    Color backgroundColor;
    Color textColor;
    Color borderColor;

    if (quiz.isQuestionReviewed(index)) {
      backgroundColor = reviewColor;
      borderColor = reviewColor;
      textColor = Colors.black;
    } else if (quiz.isQuestionAttempted(index)) {
      backgroundColor = primaryColor;
      borderColor = primaryColor;
      textColor = Colors.white;
    } else if (quiz.isQuestionVisited(index)) {
      backgroundColor = wrongColor;
      borderColor = wrongColor;
      textColor = Colors.white;
    } else {
      backgroundColor = Colors.white;
      borderColor = const Color(0xFF999999);
      textColor = Colors.black;
    }

    final isCurrentQuestion = quiz.currentQuestionIndex == index;

    if (isCurrentQuestion) {
      borderColor = Colors.black;
    }

    return InkWell(
      onTap: () {
        quiz.goToQuestion(index);
        Navigator.pop(context);
      },
      borderRadius: BorderRadius.circular(5),
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(5),
          border: Border.all(
            color: borderColor,
            width: isCurrentQuestion ? 2.5 : 1.5,
          ),
        ),
        child: Text(
          '${index + 1}',
          style: TextStyle(
            color: textColor,
            fontSize: 17,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Future<bool> _confirmFinalSubmission(BuildContext context) async {
    return await showDialog<bool>(
          context: context,
          builder: (dialogContext) {
            return AlertDialog(
              title: const Text('Submit quiz?'),
              content: const Text(
                'Are you sure you want to finish '
                'and submit the quiz?',
              ),
              actions: [
                TextButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, false);
                  },
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(dialogContext, true);
                  },
                  child: const Text('Submit'),
                ),
              ],
            );
          },
        ) ??
        false;
  }
}

class _LegendItem extends StatelessWidget {
  const _LegendItem({
    required this.color,
    required this.count,
    required this.label,
    this.borderColor,
  });

  final Color color;
  final Color? borderColor;
  final int count;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: borderColor ?? color, width: 1.5),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          '$count',
          style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w500),
        ),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
      ],
    );
  }
}
