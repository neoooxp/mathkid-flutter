import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';

class StudentListPage extends StatefulWidget {
  const StudentListPage({super.key});

  @override
  State<StudentListPage> createState() => _StudentListPageState();
}

class _StudentListPageState extends State<StudentListPage> {
  List<UserModel> _students = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadStudents();
  }

  Future<void> _loadStudents() async {
    setState(() => _isLoading = true);

    final result = await ApiService.get(
      ApiConstants.getStudents,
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

  Future<void> _pairWithStudent(UserModel student) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Pair with Student'),
        content: Text('Add ${student.name} to your student list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.teacherColor),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    LoadingDialog.show(context, message: 'Pairing...');

    final teacherId = await StorageService.getUserId();
    final result = await ApiService.post(ApiConstants.pairStudent, {
      'student_id': student.id,
      'teacher_id': teacherId,
    });

    if (!mounted) return;
    LoadingDialog.hide(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['success'] == true
            ? '${student.name} paired successfully!'
            : result['message'] ?? 'Failed to pair'),
        backgroundColor: result['success'] == true
            ? AppColors.success
            : AppColors.error,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Student List',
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
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppColors.teacherColor.withOpacity(0.05),
              child: const Text(
                'Tap a student to pair with them.',
                style: TextStyle(color: AppColors.textMedium),
              ),
            ),
            Expanded(
              child: _students.isEmpty
                  ? const Center(
                  child: Text('No students found.',
                      style:
                      TextStyle(color: AppColors.textMedium)))
                  : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _students.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final student = _students[index];
                  return Card(
                    shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(14)),
                    elevation: 1,
                    child: ListTile(
                      contentPadding:
                      const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: CircleAvatar(
                        backgroundColor: AppColors.studentColor
                            .withOpacity(0.2),
                        child: student.profileImage != null
                            ? ClipOval(
                          child: Image.network(
                            student.profileImage!,
                            fit: BoxFit.cover,
                            errorBuilder: (_,
                                __,
                                ___) =>
                            const Icon(
                              Icons.face_rounded,
                              color:
                              AppColors.studentColor,
                            ),
                          ),
                        )
                            : const Icon(Icons.face_rounded,
                            color:
                            AppColors.studentColor),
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
                      trailing: OutlinedButton(
                        onPressed: () =>
                            _pairWithStudent(student),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(
                              color: AppColors.teacherColor),
                          shape: RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(10)),
                        ),
                        child: const Text('Pair',
                            style: TextStyle(
                                color:
                                AppColors.teacherColor)),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}