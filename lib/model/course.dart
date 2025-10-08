class Course {
  final String courseCode;
  final String courseName;
  final int credit;

  Course({
    required this.courseCode,
    required this.courseName,
    required this.credit,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    return Course(
      courseCode: json['course_code'],
      courseName: json['course_name'],
      credit: int.parse(json['credit'].toString()),
    );
  }
}
