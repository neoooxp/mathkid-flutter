import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/auth_service.dart';
import '../services/storage_service.dart';
import '../../features/auth/login_page.dart';

class AppDrawer extends StatefulWidget {
  final String role; // 'student' or 'teacher'

  const AppDrawer({super.key, required this.role});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  String _name = '';
  String _grade = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final name = await StorageService.getUserName();
    final grade = await StorageService.getGrade();
    setState(() {
      _name = name ?? '';
      _grade = grade ?? '';
    });
  }

  void _logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Logout'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            child: const Text('Logout'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await AuthService.logout();
      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginPage()),
              (_) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTeacher = widget.role == 'teacher';
    final roleColor = isTeacher ? AppColors.teacherColor : AppColors.studentColor;

    return Drawer(
      child: Column(
        children: [
          // Header
          UserAccountsDrawerHeader(
            decoration: BoxDecoration(color: roleColor),
            accountName: Text(
              _name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            accountEmail: Text(
              _grade.isNotEmpty ? _grade : (isTeacher ? 'Teacher' : 'Student'),
            ),
            currentAccountPicture: CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(
                isTeacher ? Icons.school : Icons.face,
                color: roleColor,
                size: 36,
              ),
            ),
          ),

          // Nav items
          _DrawerItem(
            icon: Icons.home_rounded,
            label: 'Home',
            onTap: () => Navigator.pop(context),
          ),

          if (!isTeacher) ...[
            _DrawerItem(
              icon: Icons.people_rounded,
              label: 'Teacher List',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.person_rounded,
              label: 'My Teacher',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.bar_chart_rounded,
              label: 'Quiz Scores',
              onTap: () => Navigator.pop(context),
            ),
          ],

          if (isTeacher) ...[
            _DrawerItem(
              icon: Icons.people_rounded,
              label: 'Student List',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.supervised_user_circle_rounded,
              label: 'My Students',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.add_circle_rounded,
              label: 'Create Quiz',
              onTap: () => Navigator.pop(context),
            ),
            _DrawerItem(
              icon: Icons.quiz_rounded,
              label: 'My Quizzes',
              onTap: () => Navigator.pop(context),
            ),
          ],

          const Spacer(),
          const Divider(),

          _DrawerItem(
            icon: Icons.logout_rounded,
            label: 'Logout',
            color: AppColors.error,
            onTap: _logout,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

class _DrawerItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;

  const _DrawerItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? AppColors.textDark),
      title: Text(
        label,
        style: TextStyle(color: color ?? AppColors.textDark),
      ),
      onTap: onTap,
    );
  }
}