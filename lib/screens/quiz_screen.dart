import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../services/xp_service.dart';
import '../models/lesson.dart';

class QuizScreen extends StatefulWidget {
  final List<Quiz> quizzes;
  const QuizScreen({super.key, required this.quizzes});
  @override
  _QuizScreenState createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Map<int, String> _selectedAnswers = {};
  bool _completed = false;
  int _score = 0;

  void _selectAnswer(int questionIndex, String answer) {
    if (_completed) return;
    setState(() { _selectedAnswers[questionIndex] = answer; });
  }

  void _submitQuiz() {
    int correct = 0;
    for (int i = 0; i < widget.quizzes.length; i++) {
      if (_selectedAnswers[i] == widget.quizzes[i].answer) correct++;
    }
    setState(() { _score = correct; _completed = true; });
    _awardXP(correct);
  }

  void _awardXP(int correct) async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final user = userProvider.user;
    if (user != null) {
      await XPService().addXP(user.id, correct * 10);
      if (correct == widget.quizzes.length) await XPService().addAchievement(user.id, 'quiz_master');
    }
  }

  @override
  Widget build(BuildContext context) {
    final allAnswered = _selectedAnswers.length == widget.quizzes.length;
    return Scaffold(
      appBar: AppBar(title: Text(_completed ? 'Quiz Results' : 'Quiz (${_selectedAnswers.length}/${widget.quizzes.length})')),
      body: _completed ? _buildResultsView() : _buildQuizView(allAnswered),
    );
  }

  Widget _buildQuizView(bool allAnswered) {
    return Column(children: [
      Expanded(
        child: ListView.builder(
          itemCount: widget.quizzes.length,
          itemBuilder: (context, index) {
            final quiz = widget.quizzes[index];
            final selected = _selectedAnswers[index];
            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    CircleAvatar(
                      backgroundColor: selected != null ? (selected == quiz.answer ? Colors.green : Colors.orange) : Colors.grey,
                      child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(quiz.question, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
                  ]),
                  const SizedBox(height: 16),
                  ...quiz.options.map((option) => RadioListTile<String>(
                    title: Text(option),
                    value: option,
                    groupValue: selected,
                    onChanged: (value) => _selectAnswer(index, value!),
                    activeColor: option == quiz.answer ? Colors.green : Theme.of(context).colorScheme.primary,
                  )),
                ]),
              ),
            );
          },
        ),
      ),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(color: Theme.of(context).cardColor, boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)]),
        child: SafeArea(
          child: SizedBox(
            width: double.infinity, height: 56,
            child: ElevatedButton.icon(
              onPressed: allAnswered ? _submitQuiz : null,
              icon: const Icon(Icons.check_circle, size: 28),
              label: Text(allAnswered ? 'Submit Quiz' : 'Answer all questions (${_selectedAnswers.length}/${widget.quizzes.length})', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(backgroundColor: allAnswered ? Colors.green : Colors.grey, foregroundColor: Colors.white, elevation: allAnswered ? 4 : 0),
            ),
          ),
        ),
      ),
    ]);
  }

  Widget _buildResultsView() {
    final percentage = (_score / widget.quizzes.length * 100).round();
    final isPerfect = _score == widget.quizzes.length;
    return Center(child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(isPerfect ? Icons.emoji_events : (percentage >= 70 ? Icons.thumb_up : Icons.school), size: 80, color: isPerfect ? Colors.amber : (percentage >= 70 ? Colors.green : Colors.orange)),
        const SizedBox(height: 24),
        Text('Quiz Completed!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 16),
        Text('$_score / ${widget.quizzes.length} correct', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),
        Text('$percentage%', style: Theme.of(context).textTheme.headlineMedium?.copyWith(color: isPerfect ? Colors.green : (percentage >= 70 ? Colors.blue : Colors.orange), fontWeight: FontWeight.bold)),
        const SizedBox(height: 24),
        if (isPerfect)
          Card(
            color: Colors.amber,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    'Perfect Score! +${widget.quizzes.length * 10} XP',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          )
        else
          Text('+${_score * 10} XP earned', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 32),
        ElevatedButton.icon(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.arrow_back), label: const Text('Back to Lesson', style: TextStyle(fontSize: 16)), style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16))),
      ]),
    ));
  }
}
