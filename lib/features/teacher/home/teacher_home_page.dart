import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/quiz_result_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/logout_button.dart';

class TeacherHomePage extends StatefulWidget {
  const TeacherHomePage({super.key});

  @override
  State<TeacherHomePage> createState() => _TeacherHomePageState();
}

class _TeacherHomePageState extends State<TeacherHomePage> {
  String _name = '';
  List<QuizResultModel> _recentCompletions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    final name = await StorageService.getUserName();
    final userId = await StorageService.getUserId();
    setState(() => _name = name ?? '');

    final result = await ApiService.get(
      '${ApiConstants.getRecentCompletions}?teacher_id=$userId',
    );

    if (result['success'] == true && result['completions'] != null) {
      final completions = (result['completions'] as List)
          .map((r) => QuizResultModel.fromJson(r))
          .toList();
      setState(() {
        _recentCompletions = completions;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('MathKid',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.teacherColor,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: const [LogoutButton()],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome banner
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      AppColors.teacherColor,
                      Color(0xFF8B85FF),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Hi, $_name! 👋',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Welcome back, Teacher',
                            style: TextStyle(
                                color: Colors.white70, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                    // Network image example (Anthropic CDN avatar)
                    CircleAvatar(
                      radius: 36,
                      backgroundColor: Colors.white24,
                      child: ClipOval(
                        child: Image.network(
                          'https://api.dicebear.com/7.x/avataaars/png?seed=$_name',
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.school_rounded,
                            size: 36,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 28),

              // Recent activity section
              Row(
                children: [
                  const Icon(Icons.notifications_active_rounded,
                      color: AppColors.teacherColor, size: 22),
                  const SizedBox(width: 8),
                  const Text(
                    'Recent Quiz Completions',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              if (_isLoading)
                const Center(
                    child: CircularProgressIndicator(
                        color: AppColors.teacherColor))
              else if (_recentCompletions.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Column(
                    children: [
                      Icon(Icons.inbox_rounded,
                          size: 48, color: AppColors.textLight),
                      SizedBox(height: 12),
                      Text(
                        'No quiz completions yet.',
                        style: TextStyle(color: AppColors.textMedium),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Assign quizzes to your students to see activity here.',
                        style: TextStyle(
                            color: AppColors.textLight, fontSize: 12),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _recentCompletions.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _recentCompletions[index];
                    final color = item.percentage >= 0.8
                        ? AppColors.success
                        : item.percentage >= 0.5
                        ? AppColors.warning
                        : AppColors.error;

                    return Card(
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 1,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        leading: CircleAvatar(
                          backgroundColor:
                          AppColors.teacherColor.withOpacity(0.15),
                          child: const Icon(Icons.face_rounded,
                              color: AppColors.teacherColor),
                        ),
                        title: Text(
                          item.studentName ?? 'Student',
                          style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              color: AppColors.textDark),
                        ),
                        subtitle: Text(
                          'Completed: ${item.quizTitle}',
                          style: const TextStyle(
                              color: AppColors.textMedium, fontSize: 12),
                        ),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item.scoreLabel,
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
      ),
    );
  }
}