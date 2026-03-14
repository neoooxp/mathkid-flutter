import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/quiz_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';

class MyQuizzesPage extends StatefulWidget {
  const MyQuizzesPage({super.key});

  @override
  State<MyQuizzesPage> createState() => _MyQuizzesPageState();
}

class _MyQuizzesPageState extends State<MyQuizzesPage> {
  List<QuizModel> _quizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    setState(() => _isLoading = true);
    final teacherId = await StorageService.getUserId();

    final result = await ApiService.get(
      '${ApiConstants.getTeacherQuizzes}?teacher_id=$teacherId',
    );

    if (result['success'] == true && result['quizzes'] != null) {
      final quizzes = (result['quizzes'] as List)
          .map((q) => QuizModel.fromJson(q))
          .toList();
      setState(() {
        _quizzes = quizzes;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _showQuizDetail(QuizModel quiz) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      isScrollControlled: true,
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                quiz.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '${quiz.questions.length} question(s)',
                style: const TextStyle(color: AppColors.textMedium),
              ),
              const SizedBox(height: 16),
              const Divider(),
              Expanded(
                child: quiz.questions.isEmpty
                    ? const Center(
                    child: Text('No question details available.',
                        style:
                        TextStyle(color: AppColors.textMedium)))
                    : ListView.separated(
                  controller: scrollController,
                  itemCount: quiz.questions.length,
                  separatorBuilder: (_, __) =>
                  const Divider(height: 24),
                  itemBuilder: (_, index) {
                    final q = quiz.questions[index];
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Q${index + 1}: ${q.questionText}',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 6),
                        ...['A', 'B', 'C', 'D'].map((opt) {
                          final text = opt == 'A'
                              ? q.optionA
                              : opt == 'B'
                              ? q.optionB
                              : opt == 'C'
                              ? q.optionC
                              : q.optionD;
                          final isCorrect =
                              q.correctOption == opt;
                          return Row(
                            children: [
                              Icon(
                                isCorrect
                                    ? Icons.check_circle_rounded
                                    : Icons.circle_outlined,
                                size: 16,
                                color: isCorrect
                                    ? AppColors.success
                                    : AppColors.textLight,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                '$opt. $text',
                                style: TextStyle(
                                  color: isCorrect
                                      ? AppColors.success
                                      : AppColors.textDark,
                                  fontWeight: isCorrect
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                              ),
                            ],
                          );
                        }),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteQuiz(QuizModel quiz) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Delete Quiz'),
        content: Text(
            'Are you sure you want to delete "${quiz.title}"? This cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    LoadingDialog.show(context, message: 'Deleting...');

    final result = await ApiService.post(
      '${ApiConstants.deleteQuiz}/${quiz.id}/delete',
      {},
    );

    if (!mounted) return;
    LoadingDialog.hide(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] == true
            ? '"${quiz.title}" deleted.'
            : result['message'] ?? 'Failed to delete.'),
        backgroundColor: result['success'] == true
            ? AppColors.success
            : AppColors.error,
      ),
    );

    if (result['success'] == true) _loadQuizzes();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Quizzes',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.teacherColor,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
          child:
          CircularProgressIndicator(color: AppColors.teacherColor))
          : RefreshIndicator(
        onRefresh: _loadQuizzes,
        child: _quizzes.isEmpty
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.quiz_rounded,
                    size: 64, color: AppColors.textLight),
                SizedBox(height: 16),
                Text(
                  'No quizzes yet.',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Go to "Create" to make your first quiz!',
                  style:
                  TextStyle(color: AppColors.textMedium),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _quizzes.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final quiz = _quizzes[index];
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 1,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                onTap: () => _showQuizDetail(quiz),
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.teacherColor
                        .withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.quiz_rounded,
                      color: AppColors.teacherColor),
                ),
                title: Text(quiz.title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold)),
                subtitle: Text(
                  '${quiz.questions.length} question(s)',
                  style: const TextStyle(
                      color: AppColors.textMedium,
                      fontSize: 12),
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_rounded,
                      color: AppColors.error),
                  onPressed: () => _deleteQuiz(quiz),
                  tooltip: 'Delete quiz',
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}