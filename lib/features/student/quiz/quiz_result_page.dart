import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

class QuizResultPage extends StatelessWidget {
  final String quizTitle;
  final int score;
  final int total;
  final bool saved;

  const QuizResultPage({
    super.key,
    required this.quizTitle,
    required this.score,
    required this.total,
    required this.saved,
  });

  double get _percentage => total == 0 ? 0 : score / total;

  Color get _scoreColor {
    if (_percentage >= 0.8) return AppColors.success;
    if (_percentage >= 0.5) return AppColors.warning;
    return AppColors.error;
  }

  String get _emoji {
    if (_percentage >= 0.8) return '🎉';
    if (_percentage >= 0.5) return '👍';
    return '💪';
  }

  String get _message {
    if (_percentage >= 0.8) return 'Excellent work!';
    if (_percentage >= 0.5) return 'Good effort!';
    return 'Keep practising!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Result card
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24)),
                elevation: 3,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Text(_emoji, style: const TextStyle(fontSize: 56)),
                      const SizedBox(height: 12),
                      Text(
                        quizTitle,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textDark,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),

                      // Score circle
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: _scoreColor.withOpacity(0.12),
                          border: Border.all(color: _scoreColor, width: 4),
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                '$score',
                                style: TextStyle(
                                  fontSize: 36,
                                  fontWeight: FontWeight.bold,
                                  color: _scoreColor,
                                ),
                              ),
                              Text(
                                'out of $total',
                                style: const TextStyle(
                                    color: AppColors.textMedium,
                                    fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      Text(
                        _message,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: _scoreColor,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Percentage bar
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          value: _percentage,
                          minHeight: 10,
                          backgroundColor: Colors.grey[200],
                          color: _scoreColor,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${(_percentage * 100).toStringAsFixed(0)}%',
                        style: TextStyle(
                          color: _scoreColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Saved status
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    saved
                        ? Icons.cloud_done_rounded
                        : Icons.cloud_off_rounded,
                    size: 16,
                    color: saved ? AppColors.success : AppColors.error,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    saved
                        ? 'Your result has been saved!'
                        : 'Could not save result. Check your connection.',
                    style: TextStyle(
                      color: saved ? AppColors.success : AppColors.error,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Go to scores button
              ElevatedButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.bar_chart_rounded),
                label: const Text(
                  'Go to Results',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),

              const SizedBox(height: 12),

              // Back to home
              OutlinedButton.icon(
                onPressed: () {
                  // Pop back to shell (home)
                  Navigator.popUntil(context, (route) => route.isFirst);
                },
                icon: const Icon(Icons.home_rounded),
                label: const Text('Back to Home'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}