import 'package:flutter/material.dart';
import '../models/lesson.dart';
import 'package:provider/provider.dart';
import '../providers/progress_provider.dart';
import '../core/theme.dart';
import '../widgets/lesson_content_viewer.dart';
import '../widgets/app_background.dart';
import '../widgets/course_completion_celebration.dart';

class LessonScreen extends StatefulWidget {
  final Lesson lesson;
  final List<Lesson>? lessonSequence;
  final int? currentIndex;

  const LessonScreen({
    super.key,
    required this.lesson,
    this.lessonSequence,
    this.currentIndex,
  });

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> {
  Map<int, String> _selectedAnswers = {};
  bool _quizFinished = false;

  void _selectAnswer(int questionIndex, String answer) {
    if (_quizFinished) return;
    setState(() {
      _selectedAnswers[questionIndex] = answer;
    });
  }

  void _finishQuiz(List<Quiz> quizzes) {
    if (_selectedAnswers.length < quizzes.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: kDark,
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          content: const Text(
              'Please answer all questions before finishing the quiz.'),
        ),
      );
      return;
    }
    setState(() {
      _quizFinished = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final quizzes = widget.lesson.quiz
        .map((q) =>
            Quiz(question: q.question, options: q.options, answer: q.answer))
        .toList();

    final hasNextLesson = widget.lessonSequence != null &&
        widget.currentIndex != null &&
        widget.currentIndex! < widget.lessonSequence!.length - 1;

    // Progress indicator - show actual completion progress
    final total = widget.lessonSequence?.length ?? 1;
    final progressProvider =
        Provider.of<ProgressProvider>(context, listen: false);

    int completedLessons = 0;
    for (var lesson in widget.lessonSequence ?? []) {
      if (progressProvider.isLessonCompleted(lesson.id) ||
          progressProvider.isLessonCompleted(lesson.title)) {
        completedLessons++;
      }
    }

    final current = (widget.currentIndex ?? 0) + 1;
    final progressValue = completedLessons / total;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        elevation: 0,
        centerTitle: true,
        title: Column(
          children: [
            Text(
              widget.lesson.title,
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              '$completedLessons of $total completed',
              style: const TextStyle(fontSize: 11, color: kGrey),
            ),
          ],
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(4),
          child: LinearProgressIndicator(
            value: progressValue,
            backgroundColor: const Color(0xFFE0E2F0),
            valueColor: const AlwaysStoppedAnimation<Color>(kPrimary),
            minHeight: 4,
          ),
        ),
      ),
      body: AppBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Lesson Content ──────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 16,
                        offset: const Offset(0, 4)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kPrimary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.menu_book_rounded,
                              color: Theme.of(context).colorScheme.primary, size: 20),
                        ),
                        const SizedBox(width: 10),
                        Text('Lesson Content',
                            style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                fontWeight: FontWeight.w600,
                                fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    LessonContentViewer(content: widget.lesson.summary),
                  ],
                ),
              ),

              // ── Quiz Section ────────────────────────────────────────────
              if (quizzes.isNotEmpty) ...[
                const SizedBox(height: 32),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.quiz_rounded,
                          color: Color(0xFFF59E0B), size: 20),
                    ),
                    const SizedBox(width: 10),
                    Text('Knowledge Check',
                        style: Theme.of(context).textTheme.titleLarge),
                    const Spacer(),
                    Text(
                        quizzes.length == 1
                            ? '1 question'
                            : '${quizzes.length} questions',
                        style: TextStyle(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6), fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 16),
                ...quizzes.asMap().entries.map((entry) {
                  final index = entry.key;
                  final quiz = entry.value;
                  final selected = _selectedAnswers[index];

                  return Container(
                    margin: const EdgeInsets.only(bottom: 16),
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(18),
                      boxShadow: [
                        BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 12)
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${index + 1}. ${quiz.question}',
                          style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                              color: Theme.of(context).colorScheme.onSurface,
                              height: 1.5),
                        ),
                        const SizedBox(height: 14),
                        ...quiz.options.map((option) {
                          final isSelected = selected == option;
                          final isCorrect = option == quiz.answer;
                          final isLight = Theme.of(context).brightness == Brightness.light;
                          Color bgColor = isLight ? Theme.of(context).scaffoldBackgroundColor : const Color(0xFF2E4A6F);
                          Color borderColor = isLight ? Colors.grey.withOpacity(0.3) : const Color(0xFF4A5A7F);
                          Color textColor = Theme.of(context).colorScheme.onSurface;

                          if (_quizFinished) {
                            if (isCorrect) {
                              bgColor = isLight ? const Color(0xFFD1FAE5) : const Color(0xFF1E4A3F); // Light Emerald / Dark Green
                              borderColor = isLight ? const Color(0xFF10B981) : const Color(0xFF27C93F);
                              textColor = isLight ? const Color(0xFF065F46) : Colors.white;
                            } else if (isSelected) {
                              bgColor = isLight ? const Color(0xFFFEE2E2) : const Color(0xFF4A1E1E); // Light Red / Dark Red
                              borderColor = isLight ? const Color(0xFFEF4444) : const Color(0xFFFF5F56);
                              textColor = isLight ? const Color(0xFF991B1B) : Colors.white;
                            }
                          } else if (isSelected) {
                            bgColor = kPrimary.withOpacity(isLight ? 0.08 : 0.2);
                            borderColor = kPrimary;
                            textColor = isLight ? kPrimary : Colors.white;
                          } else {
                            bgColor = isLight ? Theme.of(context).scaffoldBackgroundColor : const Color(0xFF2E4A6F);
                            borderColor = isLight ? Colors.grey.withOpacity(0.3) : const Color(0xFF4A5A7F);
                            textColor = Theme.of(context).colorScheme.onSurface;
                          }

                          return GestureDetector(
                            onTap: () => _selectAnswer(index, option),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 12),
                              decoration: BoxDecoration(
                                color: bgColor,
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: borderColor, width: 1.5),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      option,
                                      style: TextStyle(
                                          color: textColor,
                                          fontWeight: FontWeight.w500,
                                          fontSize: 14),
                                    ),
                                  ),
                                  if (_quizFinished && isCorrect)
                                    const Icon(Icons.check_circle_rounded,
                                        color: Color(0xFF10B981), size: 18)
                                  else if (_quizFinished &&
                                      isSelected &&
                                      !isCorrect)
                                    const Icon(Icons.cancel_rounded,
                                        color: Color(0xFFEF4444), size: 18)
                                  else if (isSelected)
                                    Icon(
                                        Icons.radio_button_checked_rounded,
                                        color: Theme.of(context).colorScheme.primary,
                                        size: 18)
                                  else
                                    Icon(
                                        Icons.radio_button_unchecked_rounded,
                                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                                        size: 18),
                                ],
                              ),
                            ),
                          );
                        }),
                      ],
                    ),
                  );
                }),
              ],

              // ── Action Buttons ──────────────────────────────────────────
              const SizedBox(height: 24),
              Row(
                children: [
                  if (quizzes.isNotEmpty) ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed:
                            _quizFinished ? null : () => _finishQuiz(quizzes),
                        icon: const Icon(Icons.check_circle_outline_rounded,
                            size: 18),
                        label:
                            Text(_quizFinished ? 'Quiz Done ✓' : 'Submit Quiz'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _quizFinished
                              ? const Color(0xFF10B981)
                              : const Color(0xFFF59E0B),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                  ],
                  if (hasNextLesson)
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (quizzes.isNotEmpty && !_quizFinished)
                            ? null
                            : () {
                                Provider.of<ProgressProvider>(context,
                                        listen: false)
                                    .markLessonCompleted(widget.lesson.title);
                                final nextLesson = widget
                                    .lessonSequence![widget.currentIndex! + 1];
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => LessonScreen(
                                      lesson: nextLesson,
                                      lessonSequence: widget.lessonSequence,
                                      currentIndex: widget.currentIndex! + 1,
                                    ),
                                  ),
                                );
                              },
                        icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                        label: const Text('Next Lesson'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kPrimary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    )
                  else
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: (quizzes.isNotEmpty && !_quizFinished)
                            ? null
                            : () {
                                Provider.of<ProgressProvider>(context,
                                        listen: false)
                                    .markLessonCompleted(widget.lesson.title);

                                // Show course completion celebration
                                showCourseCompletionDialog(
                                  context,
                                  'Course Completed', // You can pass actual course title here
                                  onViewCertificate: () {
                                    Navigator.pop(context); // Close celebration
                                    Navigator.pop(
                                        context); // Close lesson screen
                                    // Navigate to certificates screen
                                    Navigator.pushNamed(
                                        context, '/certificates');
                                  },
                                  onShare: () {
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'Sharing your achievement...')),
                                    );
                                  },
                                  onContinue: () {
                                    Navigator.pop(context);
                                    Navigator.pop(context);
                                  },
                                );
                              },
                        icon: const Icon(Icons.flag_rounded, size: 18),
                        label: const Text('Finish Course'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          elevation: 0,
                          textStyle: const TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 14),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
