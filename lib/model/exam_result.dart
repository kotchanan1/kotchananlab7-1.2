class ExamResult {
  final String studentCode;
  final String courseCode;
  final int examScore;
  final String grade;

  ExamResult({
    required this.studentCode,
    required this.courseCode,
    required this.examScore,
    required this.grade,
  });

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      studentCode: json['student_code'],
      courseCode: json['course_code'],
      examScore: int.parse(json['exam_score'].toString()),
      grade: json['grade'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'student_code': studentCode,
      'course_code': courseCode,
      'exam_score': examScore,
      'grade': grade,
    };
  }
}
