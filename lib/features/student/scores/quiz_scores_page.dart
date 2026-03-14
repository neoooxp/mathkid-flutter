import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/models/quiz_result_model.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';

class QuizScoresPage extends StatefulWidget {
  const QuizScoresPage({super.key});

  @override
  State<QuizScoresPage> createState() => _QuizScoresPageState();
}

class _QuizScoresPageState extends State<QuizScoresPage> {
  List<QuizResultModel> _results = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadResults();
  }

  Future<void> _loadResults() async {
    setState(() => _isLoading = true);
    final userId = await StorageService.getUserId();

    final result = await ApiService.get(
      '${ApiConstants.getStudentResults}?student_id=$userId',
    );

    if (result['success'] == true && result['results'] != null) {
      final results = (result['results'] as List)
          .map((r) => QuizResultModel.fromJson(r))
          .toList();
      setState(() {
        _results = results;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  void _showResultDetail(QuizResultModel result) {
    final color = result.percentage >= 0.8
        ? AppColors.success
        : result.percentage >= 0.5
        ? AppColors.warning
        : AppColors.error;

    // Modal bottom sheet for detail view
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
            const SizedBox(height: 20),
            Text(
              result.quizTitle,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: _StatBox(
                    label: 'Score',
                    value: result.scoreLabel,
                    color: color,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatBox(
                    label: 'Percentage',
                    value: '${(result.percentage * 100).toStringAsFixed(0)}%',
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: result.percentage,
                minHeight: 10,
                backgroundColor: Colors.grey[200],
                color: color,
              ),
            ),
            if (result.completedAt != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  const Icon(Icons.access_time_rounded,
                      size: 16, color: AppColors.textLight),
                  const SizedBox(width: 6),
                  Text(
                    'Completed: ${result.completedAt}',
                    style: const TextStyle(
                        color: AppColors.textMedium, fontSize: 13),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: () => Navigator.pop(context),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text('Close',
                  style: TextStyle(color: AppColors.primary)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Quiz Scores',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
      ),
      body: _isLoading
          ? const Center(
          child: CircularProgressIndicator(color: AppColors.primary))
          : RefreshIndicator(
        onRefresh: _loadResults,
        child: _results.isEmpty
            ? const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.bar_chart_rounded,
                  size: 64, color: AppColors.textLight),
              SizedBox(height: 16),
              Text(
                'No quizzes completed yet.',
                style:
                TextStyle(color: AppColors.textMedium),
              ),
            ],
          ),
        )
            : ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: _results.length,
          separatorBuilder: (_, __) =>
          const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final result = _results[index];
            final color = result.percentage >= 0.8
                ? AppColors.success
                : result.percentage >= 0.5
                ? AppColors.warning
                : AppColors.error;

            return Card(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
              elevation: 1,
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                onTap: () => _showResultDetail(result),
                leading: CircleAvatar(
                  backgroundColor: color.withOpacity(0.15),
                  child: Icon(Icons.quiz_rounded,
                      color: color, size: 22),
                ),
                title: Text(
                  result.quizTitle,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark),
                ),
                subtitle: Text(
                  result.completedAt ?? '',
                  style: const TextStyle(
                      color: AppColors.textLight,
                      fontSize: 12),
                ),
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    result.scoreLabel,
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatBox(
      {required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(label,
              style: const TextStyle(
                  color: AppColors.textMedium, fontSize: 12)),
        ],
      ),
    );
  }
}