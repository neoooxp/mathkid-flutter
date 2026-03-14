import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/user_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class MyTeacherPage extends StatefulWidget {
  const MyTeacherPage({super.key});

  @override
  State<MyTeacherPage> createState() => _MyTeacherPageState();
}

class _MyTeacherPageState extends State<MyTeacherPage> {
  UserModel? _teacher;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTeacher();
  }

  Future<void> _loadTeacher() async {
    setState(() => _isLoading = true);
    final userId = await StorageService.getUserId();

    final result = await ApiService.get(
      '${ApiConstants.getMyTeacher}?student_id=$userId',
    );

    if (result['success'] == true && result['teacher'] != null) {
      setState(() {
        _teacher = UserModel.fromJson(result['teacher']);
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
        title: const Text('My Teacher',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : _teacher == null
          ? const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_off_rounded,
                  size: 64, color: AppColors.textLight),
              SizedBox(height: 16),
              Text(
                'No teacher paired yet.',
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 8),
              Text(
                'Go to the Teachers tab to find and pair with a teacher.',
                style: TextStyle(color: AppColors.textMedium),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            // Teacher avatar
            CircleAvatar(
              radius: 56,
              backgroundColor:
              AppColors.teacherColor.withOpacity(0.2),
              child: _teacher!.profileImage != null
                  ? ClipOval(
                child: Image.network(
                  _teacher!.profileImage!,
                  width: 112,
                  height: 112,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.school_rounded,
                    size: 56,
                    color: AppColors.teacherColor,
                  ),
                ),
              )
                  : const Icon(Icons.school_rounded,
                  size: 56, color: AppColors.teacherColor),
            ),
            const SizedBox(height: 16),

            Text(
              _teacher!.name,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(
                  horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: AppColors.teacherColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                'Teacher',
                style: TextStyle(
                    color: AppColors.teacherColor,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 24),

            // Info card
            Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    _InfoRow(
                        icon: Icons.email_rounded,
                        label: 'Email',
                        value: _teacher!.email),
                    if (_teacher!.grade != null) ...[
                      const Divider(height: 24),
                      _InfoRow(
                          icon: Icons.grade_rounded,
                          label: 'Grade',
                          value: _teacher!.grade!),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: AppColors.primary, size: 20),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: const TextStyle(
                    color: AppColors.textLight, fontSize: 12)),
            Text(value,
                style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textDark)),
          ],
        ),
      ],
    );
  }
}