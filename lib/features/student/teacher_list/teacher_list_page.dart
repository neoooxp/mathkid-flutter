import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';

class TeacherListPage extends StatefulWidget {
  const TeacherListPage({super.key});

  @override
  State<TeacherListPage> createState() => _TeacherListPageState();
}

class _TeacherListPageState extends State<TeacherListPage> {
  List<UserModel> _teachers = [];
  bool _isLoading = true;
  bool _isPaired = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    final userId = await StorageService.getUserId();

    // Check if already paired
    final pairingResult = await ApiService.get(
      '${ApiConstants.getMyTeacher}?student_id=$userId',
    );

    if (pairingResult['success'] == true && pairingResult['teacher'] != null) {
      setState(() {
        _isPaired = true;
        _isLoading = false;
      });
      return;
    }

    // Load teacher list
    final result = await ApiService.get(ApiConstants.getTeachers);

    if (result['success'] == true && result['teachers'] != null) {
      final teachers = (result['teachers'] as List)
          .map((t) => UserModel.fromJson(t))
          .toList();
      setState(() {
        _teachers = teachers;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _pairWithTeacher(UserModel teacher) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Pair with Teacher'),
        content: Text(
          'Do you want to pair with ${teacher.name}?\nYou can only have one teacher.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Confirm'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    LoadingDialog.show(context, message: 'Pairing...');

    final userId = await StorageService.getUserId();
    final result = await ApiService.post(ApiConstants.pairStudent, {
      'student_id': userId,
      'teacher_id': teacher.id,
    });

    if (!mounted) return;
    LoadingDialog.hide(context);

    if (result['success'] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Successfully paired with teacher!'),
          backgroundColor: AppColors.success,
        ),
      );
      _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to pair'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Teacher List',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : _isPaired
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.check_circle_rounded,
                  size: 64, color: AppColors.success),
              SizedBox(height: 16),
              Text(
                'You already have a teacher!',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Go to "My Teacher" tab to see your teacher\'s info.',
                style: TextStyle(color: AppColors.textMedium),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadData,
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: AppColors.primary.withOpacity(0.05),
              child: const Text(
                'Choose a teacher to pair with.',
                style: TextStyle(color: AppColors.textMedium),
              ),
            ),
            Expanded(
              child: _teachers.isEmpty
                  ? const Center(
                  child: Text('No teachers available.',
                      style: TextStyle(
                          color: AppColors.textMedium)))
                  : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: _teachers.length,
                separatorBuilder: (_, __) =>
                const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final teacher = _teachers[index];
                  return _TeacherCard(
                    teacher: teacher,
                    onPair: () => _pairWithTeacher(teacher),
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

class _TeacherCard extends StatelessWidget {
  final UserModel teacher;
  final VoidCallback onPair;

  const _TeacherCard({required this.teacher, required this.onPair});

  @override
  Widget build(BuildContext context) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      elevation: 1,
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: AppColors.teacherColor.withOpacity(0.2),
          child: teacher.profileImage != null
              ? ClipOval(
            child: Image.network(
              teacher.profileImage!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const Icon(
                Icons.school_rounded,
                color: AppColors.teacherColor,
              ),
            ),
          )
              : const Icon(Icons.school_rounded,
              color: AppColors.teacherColor),
        ),
        title: Text(teacher.name,
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          teacher.grade ?? 'Teacher',
          style: const TextStyle(color: AppColors.textMedium, fontSize: 12),
        ),
        trailing: OutlinedButton(
          onPressed: onPair,
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: AppColors.primary),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text('Pair',
              style: TextStyle(color: AppColors.primary)),
        ),
      ),
    );
  }
}