import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/services/api_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/widgets/loading_dialog.dart';

class CreateQuizPage extends StatefulWidget {
  const CreateQuizPage({super.key});

  @override
  State<CreateQuizPage> createState() => _CreateQuizPageState();
}

class _CreateQuizPageState extends State<CreateQuizPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  int _numQuestions = 1;

  // Each question: controllers for text, 4 options, correct answer
  final List<_QuestionEntry> _questions = [];

  @override
  void initState() {
    super.initState();
    _syncQuestions();
  }

  void _syncQuestions() {
    while (_questions.length < _numQuestions) {
      _questions.add(_QuestionEntry());
    }
    while (_questions.length > _numQuestions) {
      _questions.last.dispose();
      _questions.removeLast();
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    for (final q in _questions) {
      q.dispose();
    }
    super.dispose();
  }

  Future<void> _submitQuiz() async {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fill in all required fields.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    // Validate correct answer selected for each question
    for (int i = 0; i < _questions.length; i++) {
      if (_questions[i].correctOption == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Please select the correct answer for Question ${i + 1}.'),
            backgroundColor: AppColors.warning,
          ),
        );
        return;
      }
    }

    LoadingDialog.show(context, message: 'Creating quiz...');

    final teacherId = await StorageService.getUserId();

    final questionsPayload = _questions.map((q) => {
      'question_text': q.questionController.text.trim(),
      'option_a': q.optionControllers[0].text.trim(),
      'option_b': q.optionControllers[1].text.trim(),
      'option_c': q.optionControllers[2].text.trim(),
      'option_d': q.optionControllers[3].text.trim(),
      'correct_option': q.correctOption,
    }).toList();

    final result = await ApiService.post(ApiConstants.createQuiz, {
      'teacher_id': teacherId,
      'title': _titleController.text.trim(),
      'questions': questionsPayload,
    });

    if (!mounted) return;
    LoadingDialog.hide(context);

    if (result['success'] == true) {
      // Success dialog
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: AppColors.success),
              SizedBox(width: 8),
              Text('Quiz Created!'),
            ],
          ),
          content: const Text(
              'Your quiz has been saved. You can now assign it to your students.'),
          actions: [
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _resetForm();
              },
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teacherColor),
              child: const Text('Done'),
            ),
          ],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to create quiz.'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _resetForm() {
    _titleController.clear();
    setState(() {
      for (final q in _questions) q.dispose();
      _questions.clear();
      _numQuestions = 1;
      _syncQuestions();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Create Quiz',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: AppColors.teacherColor,
        foregroundColor: Colors.white,
        elevation: 0,
        automaticallyImplyLeading: false,
        actions: [
          TextButton.icon(
            onPressed: _submitQuiz,
            icon: const Icon(Icons.save_rounded, color: Colors.white),
            label: const Text('Save',
                style: TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Quiz title
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Quiz Details',
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textDark),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Quiz Title',
                          prefixIcon: Icon(Icons.title_rounded),
                          hintText: 'e.g. Addition Quiz 1',
                        ),
                        validator: (v) => (v == null || v.trim().isEmpty)
                            ? 'Please enter a quiz title'
                            : null,
                      ),
                      const SizedBox(height: 16),

                      // Number of questions stepper
                      Row(
                        children: [
                          const Text(
                            'Number of questions:',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark),
                          ),
                          const Spacer(),
                          IconButton(
                            onPressed: _numQuestions > 1
                                ? () => setState(() {
                              _numQuestions--;
                              _syncQuestions();
                            })
                                : null,
                            icon: const Icon(Icons.remove_circle_rounded),
                            color: AppColors.teacherColor,
                          ),
                          Text(
                            '$_numQuestions',
                            style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () => setState(() {
                              _numQuestions++;
                              _syncQuestions();
                            }),
                            icon: const Icon(Icons.add_circle_rounded),
                            color: AppColors.teacherColor,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Question cards
              ...List.generate(_questions.length, (index) {
                final entry = _questions[index];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Card(
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16)),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: AppColors.teacherColor,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'Question ${index + 1}',
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // Question text
                          TextFormField(
                            controller: entry.questionController,
                            decoration: const InputDecoration(
                              labelText: 'Question',
                              hintText: 'e.g. What is 2 + 2?',
                              prefixIcon:
                              Icon(Icons.help_outline_rounded),
                            ),
                            validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Please enter the question'
                                : null,
                          ),
                          const SizedBox(height: 12),

                          // 4 options
                          ...List.generate(4, (optIndex) {
                            final label = ['A', 'B', 'C', 'D'][optIndex];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: TextFormField(
                                controller:
                                entry.optionControllers[optIndex],
                                decoration: InputDecoration(
                                  labelText: 'Answer $label',
                                  prefixIcon: CircleAvatar(
                                    radius: 12,
                                    backgroundColor:
                                    entry.correctOption == label
                                        ? AppColors.success
                                        : Colors.grey[200],
                                    child: Text(
                                      label,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color:
                                        entry.correctOption == label
                                            ? Colors.white
                                            : AppColors.textMedium,
                                      ),
                                    ),
                                  ),
                                ),
                                validator: (v) =>
                                (v == null || v.trim().isEmpty)
                                    ? 'Please enter answer $label'
                                    : null,
                              ),
                            );
                          }),

                          const SizedBox(height: 12),

                          // Correct answer selector
                          const Text(
                            'Correct answer:',
                            style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textDark),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: ['A', 'B', 'C', 'D']
                                .map((label) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.only(
                                    right: 6),
                                child: GestureDetector(
                                  onTap: () => setState(() =>
                                  entry.correctOption =
                                      label),
                                  child: AnimatedContainer(
                                    duration: const Duration(
                                        milliseconds: 200),
                                    padding:
                                    const EdgeInsets.symmetric(
                                        vertical: 10),
                                    decoration: BoxDecoration(
                                      color: entry.correctOption ==
                                          label
                                          ? AppColors.success
                                          : Colors.grey[100],
                                      borderRadius:
                                      BorderRadius.circular(
                                          10),
                                      border: Border.all(
                                        color: entry.correctOption ==
                                            label
                                            ? AppColors.success
                                            : Colors.grey[300]!,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        label,
                                        style: TextStyle(
                                          fontWeight:
                                          FontWeight.bold,
                                          color:
                                          entry.correctOption ==
                                              label
                                              ? Colors.white
                                              : AppColors
                                              .textMedium,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),

              const SizedBox(height: 8),

              // Save button at bottom
              ElevatedButton.icon(
                onPressed: _submitQuiz,
                icon: const Icon(Icons.save_rounded),
                label: const Text(
                  'Save Quiz',
                  style: TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.teacherColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// Holds controllers for a single question entry
class _QuestionEntry {
  final TextEditingController questionController = TextEditingController();
  final List<TextEditingController> optionControllers = List.generate(
    4,
        (_) => TextEditingController(),
  );
  String? correctOption;

  void dispose() {
    questionController.dispose();
    for (final c in optionControllers) {
      c.dispose();
    }
  }
}