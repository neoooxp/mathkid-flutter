import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import 'student_detail_page.dart';

class MyStudentsPage extends StatefulWidget {
  const MyStudentsPage({super.key});

  @override
  State<MyStudentsPage> createState() => _MyStudentsPageState();
}

class _MyStudentsPageState extends State<MyStudentsPage> {
  List<UserModel> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);
    final teacherId = await StorageService.getUserId();

    final result = await ApiService.get(
      '${ApiConstants.getMyStudents}?teacher_id=$teacherId',
    );

    if (result['success'] == true && result['students'] != null) {
      final students = (result['students'] as List)
          .map((s) => UserModel.fromJson(s))
          .toList();
      setState(() {
        _students = students;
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
        title: const Text('My Students',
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
        onRefresh: _loadStudents,
        child: _students.isEmpty
            ? const Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.people_outline_rounded,
                    size: 64, color: AppColors.textLight),
                SizedBox(height: 16),
                Text(
                  'No students yet.',
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 8),
                Text(
                  'Go to the Students tab to pair with students.',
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
          itemCount: _students.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final student = _students[index];
            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 1,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => StudentDetailPage(
                          student: student),
                    ),
                  );
                  _loadStudents();
                },
                leading: CircleAvatar(
                  backgroundColor: AppColors.studentColor
                      .withOpacity(0.2),
                  child: student.profileImage != null
                      ? ClipOval(
                    child: Image.network(
                      student.profileImage!,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const Icon(Icons.face_rounded,
                          color:
                          AppColors.studentColor),
                    ),
                  )
                      : const Icon(Icons.face_rounded,
                      color: AppColors.studentColor),
                ),
                title: Text(student.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold)),
                subtitle: Text(
                  student.grade ?? 'Student',
                  style: const TextStyle(
                      color: AppColors.textMedium,
                      fontSize: 12),
                ),
                trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.textLight),
              ),
            );
          },
        ),
      ),
    );
  }
}