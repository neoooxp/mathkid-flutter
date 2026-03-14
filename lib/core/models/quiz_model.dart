import 'question_model.dart';

class QuizModel {
  final int id;
  final int teacherId;
  final String title;
  final String? createdAt;
  final List<QuestionModel> questions;

  QuizModel({
    required this.id,
    required this.teacherId,
    required this.title,
    this.createdAt,
    this.questions = const [],
  });

  factory QuizModel.fromJson(Map<String, dynamic> json) {
    List<QuestionModel> questionsList = [];
    if (json['questions'] != null) {
      questionsList = (json['questions'] as List)
          .map((q) => QuestionModel.fromJson(q))
          .toList();
    }

    return QuizModel(
      id: int.parse(json['id'].toString()),
      teacherId: int.parse(json['teacher_id'].toString()),
      title: json['title'] ?? '',
      createdAt: json['created_at'],
      questions: questionsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'teacher_id': teacherId,
      'title': title,
      'created_at': createdAt,
      'questions': questions.map((q) => q.toJson()).toList(),
    };
  }
}