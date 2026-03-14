import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';
import '../../../core/models/quiz_model.dart';
import '../../../core/models/quiz_result_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';

class StudentDetailPage extends StatefulWidget {
  final UserModel student;

  const StudentDetailPage({super.key, required this.student});

  @override
  State<StudentDetailPage> createState() => _StudentDetailPageState();
}

class _StudentDetailPageState extends State<StudentDetailPage> {
  List<QuizResultModel> _results = [];
  List<QuizModel> _myQuizzes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final teacherId = await StorageService.getUserId();

    final resultsResult = await ApiService.get(
      '${ApiConstants.getStudentResults}?student_id=${widget.student.id}',
    );

    final quizzesResult = await ApiService.get(
      '${ApiConstants.getTeacherQuizzes}?teacher_id=$teacherId',
    );

    List<QuizResultModel> results = [];
    List<QuizModel> quizzes = [];

    if (resultsResult['success'] == true &&
        resultsResult['results'] != null) {
      results = (resultsResult['results'] as List)
          .map((r) => QuizResultModel.fromJson(r))
          .toList();
    }

    if (quizzesResult['success'] == true &&
        quizzesResult['quizzes'] != null) {
      quizzes = (quizzesResult['quizzes'] as List)
          .map((q) => QuizModel.fromJson(q))
          .toList();
    }

    setState(() {
      _results = results;
      _myQuizzes = quizzes;
      _isLoading = false;
    });
  }

  void _showAssignQuizSheet() {
    if (_myQuizzes.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('You have no quizzes yet. Create one first!'),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    // Modal bottom sheet to select which quiz to assign
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
            const Text(
              'Assign a Quiz',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Select a quiz to assign to ${widget.student.name}:',
              style: const TextStyle(color: AppColors.textMedium),
            ),
            const SizedBox(height: 16),
            ..._myQuizzes.map(
                  (quiz) => ListTile(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                leading: const Icon(Icons.quiz_rounded,
                    color: AppColors.teacherColor),
                title: Text(quiz.title),
                trailing: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    _assignQuiz(quiz);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.teacherColor,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 8),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Assign'),
                ),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _assignQuiz(QuizModel quiz) async {
    LoadingDialog.show(context, message: 'Assigning quiz...');

    final teacherId = await StorageService.getUserId();
    final result = await ApiService.post(ApiConstants.assignQuiz, {
      'quiz_id': quiz.id,
      'student_id': widget.student.id,
      'assigned_by': teacherId,
    });

    if (!mounted) return;
    LoadingDialog.hide(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] == true
            ? '"${quiz.title}" assigned to ${widget.student.name}!'
            : result['message'] ?? 'Failed to assign quiz'),
        backgroundColor: result['success'] == true
            ? AppColors.success
            : AppColors.error,
      ),
    );

    if (result['success'] == true) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(widget.student.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.teacherColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(
          child:
          CircularProgressIndicator(color: AppColors.teacherColor))
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Student info card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 36,
                      backgroundColor:
                      AppColors.studentColor.withOpacity(0.2),
                      child: widget.student.profileImage != null
                          ? ClipOval(
                        child: Image.network(
                          widget.student.profileImage!,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                          const Icon(Icons.face_rounded,
                              size: 36,
                              color:
                              AppColors.studentColor),
                        ),
                      )
                          : const Icon(Icons.face_rounded,
                          size: 36,
                          color: AppColors.studentColor),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.student.name,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.student.grade ?? 'Student',
                            style: const TextStyle(
                                color: AppColors.textMedium),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Assign quiz button
            ElevatedButton.icon(
              onPressed: _showAssignQuizSheet,
              icon: const Icon(Icons.assignment_add),
              label: const Text(
                'Assign Quiz',
                style: TextStyle(
                    fontSize: 15, fontWeight: FontWeight.bold),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teacherColor,
                padding:
                const EdgeInsets.symmetric(vertical: 14),
              ),
            ),

            const SizedBox(height: 24),

            // Assigned quizzes results
            const Text(
              'Assigned Quizzes',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 12),

            if (_results.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Center(
                  child: Text(
                    'No quizzes completed yet.',
                    style:
                    TextStyle(color: AppColors.textMedium),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _results.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final result = _results[index];
                  final color = result.percentage >= 0.8
                      ? AppColors.success
                      : result.percentage >= 0.5
                      ? AppColors.warning
                      : AppColors.error;

                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(12)),
                    elevation: 1,
                    child: ListTile(
                      title: Text(result.quizTitle,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold)),
                      subtitle: Text(
                        result.completedAt ?? '',
                        style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textLight),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.15),
                          borderRadius:
                          BorderRadius.circular(20),
                        ),
                        child: Text(
                          result.scoreLabel,
                          style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}