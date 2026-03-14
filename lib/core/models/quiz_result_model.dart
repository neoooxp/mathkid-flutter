class QuizResultModel {
  final int id;
  final int studentId;
  final int quizId;
  final String quizTitle;
  final int score;
  final int total;
  final String? completedAt;
  final String? studentName; // populated when teacher views

  QuizResultModel({
    required this.id,
    required this.studentId,
    required this.quizId,
    required this.quizTitle,
    required this.score,
    required this.total,
    this.completedAt,
    this.studentName,
  });

  /// Percentage score 0.0 - 1.0
  double get percentage => total == 0 ? 0 : score / total;

  /// e.g. "8/10"
  String get scoreLabel => '$score/$total';

  factory QuizResultModel.fromJson(Map<String, dynamic> json) {
    return QuizResultModel(
      id: int.parse(json['id'].toString()),
      studentId: int.parse(json['student_id'].toString()),
      quizId: int.parse(json['quiz_id'].toString()),
      quizTitle: json['quiz_title'] ?? 'Quiz',
      score: int.parse(json['score'].toString()),
      total: int.parse(json['total'].toString()),
      completedAt: json['completed_at'],
      studentName: json['student_name'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'student_id': studentId,
      'quiz_id': quizId,
      'quiz_title': quizTitle,
      'score': score,
      'total': total,
      'completed_at': completedAt,
      'student_name': studentName,
    };
  }
}