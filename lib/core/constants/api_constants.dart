class ApiConstants {
  // TODO: Replace with your DigitalOcean Droplet IP or domain
  static const String baseUrl = 'http://localhost:8000/api';

  // Auth
  static const String register = '$baseUrl/register';
  static const String login    = '$baseUrl/login';

  // Users / Pairing
  static const String getTeachers   = '$baseUrl/users?role=teacher'; // student uses this
  static const String getStudents   = '$baseUrl/users?role=student'; // teacher uses this
  static const String pairStudent   = '$baseUrl/pair';
  static const String getMyTeacher  = '$baseUrl/my-teacher';         // append ?student_id=
  static const String getMyStudents = '$baseUrl/my-students';        // append ?teacher_id=

  // Quizzes
  static const String createQuiz         = '$baseUrl/quizzes';          // POST
  static const String getTeacherQuizzes  = '$baseUrl/quizzes';          // GET ?teacher_id=
  static const String getQuizDetails     = '$baseUrl/quizzes';          // GET /{id}
  static const String assignQuiz         = '$baseUrl/quizzes/assign';   // POST
  static const String getAssignedQuizzes = '$baseUrl/quizzes/assigned'; // GET ?student_id=
  static const String deleteQuiz         = '$baseUrl/quizzes';          // DELETE /{id}

  // Results
  static const String submitResult        = '$baseUrl/results';          // POST
  static const String getStudentResults   = '$baseUrl/results';          // GET ?student_id=
  static const String getRecentCompletions = '$baseUrl/results/recent';  // GET ?teacher_id=
}