class ExamResult {
  final String studentCode;
  final String courseCode;
  final String examScore;

  ExamResult({
    required this.studentCode,
    required this.courseCode,
    required this.examScore,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      studentCode: json['student_code'],
      courseCode: json['course_code'],
      examScore: json['point']
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_code': studentCode,
      'course_code': courseCode,
      'point': examScore,
    };
  }
}
