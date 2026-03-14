import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/quiz_model.dart';
import '../../../core/models/question_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';
import 'quiz_result_page.dart';

class QuizPage extends StatefulWidget {
  final QuizModel quiz;

  const QuizPage({super.key, required this.quiz});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<QuestionModel> _questions = [];
  int _currentIndex = 0;
  final Map<int, String> _answers = {}; // questionId -> chosen option
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  Future<void> _loadQuiz() async {
    final result = await ApiService.get(
        '${ApiConstants.getQuizDetails}?quiz_id=${widget.quiz.id}');

    if (result['success'] == true && result['questions'] != null) {
      setState(() {
        _questions = (result['questions'] as List)
            .map((q) => QuestionModel.fromJson(q))
            .toList();
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _selectAnswer(String option) {
    setState(() {
      _answers[_questions[_currentIndex].id] = option;
    });
  }

  Future<void> _next() async {
    if (_answers[_questions[_currentIndex].id] == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an answer before proceeding.'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_currentIndex < _questions.length - 1) {
      setState(() => _currentIndex++);
    } else {
      await _submitQuiz();
    }
  }

  Future<void> _submitQuiz() async {
    // Calculate score
    int score = 0;
    for (final question in _questions) {
      if (_answers[question.id] == question.correctOption) {
        score++;
      }
    }

    LoadingDialog.show(context, message: 'Saving results...');

    final userId = await StorageService.getUserId();
    final result = await ApiService.post(ApiConstants.submitResult, {
      'student_id': userId,
      'quiz_id': widget.quiz.id,
      'score': score,
      'total': _questions.length,
    });

    if (!mounted) return;
    LoadingDialog.hide(context);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => QuizResultPage(
          quizTitle: widget.quiz.title,
          score: score,
          total: _questions.length,
          saved: result['success'] == true,
        ),
      ),
    );
  }

  Future<bool> _confirmExit() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Exit Quiz?'),
        content: const Text(
            'Your progress will be lost. Are you sure you want to exit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Stay'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Exit'),
          ),
        ],
      ),
    );
    return confirm ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _confirmExit,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: Text(widget.quiz.title,
              style: const TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _confirmExit()) Navigator.pop(context);
            },
          ),
        ),
        body: _isLoading
            ? const Center(
            child: CircularProgressIndicator(color: AppColors.primary))
            : _questions.isEmpty
            ? const Center(child: Text('No questions found.'))
            : _buildQuizBody(),
      ),
    );
  }

  Widget _buildQuizBody() {
    final question = _questions[_currentIndex];
    final selectedAnswer = _answers[question.id];
    final progress = (_currentIndex + 1) / _questions.length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Progress
          Row(
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 8,
                    backgroundColor: Colors.grey[200],
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                '${_currentIndex + 1}/${_questions.length}',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: AppColors.textMedium),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Question card
          Card(
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16)),
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Question ${_currentIndex + 1}',
                    style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    question.questionText,
                    style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Answer options
          ...[
            ('A', question.optionA),
            ('B', question.optionB),
            ('C', question.optionC),
            ('D', question.optionD),
          ].map((entry) {
            final option = entry.$1;
            final text = entry.$2;
            final isSelected = selectedAnswer == option;

            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => _selectAnswer(option),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary.withOpacity(0.12)
                        : Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : Colors.grey[200]!,
                      width: isSelected ? 2 : 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.primary
                              : Colors.grey[100],
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            option,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : AppColors.textMedium,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          text,
                          style: TextStyle(
                            color: isSelected
                                ? AppColors.primary
                                : AppColors.textDark,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),

          const SizedBox(height: 16),

          // Next / Submit button
          ElevatedButton(
            onPressed: _next,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Text(
              _currentIndex < _questions.length - 1 ? 'Next' : 'Submit Quiz',
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}