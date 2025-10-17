import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lab7_103/model/student.dart';
import 'package:lab7_103/model/course.dart';
import 'package:lab7_103/model/exam_result.dart';

String ipA = '10.10.50.95'; // ipconf


class AddExamresultScreen extends StatefulWidget {
  const AddExamresultScreen({super.key});
  @override
  State<AddExamresultScreen> createState() => _AddExamresultScreen();
}

class _AddExamresultScreen extends State<AddExamresultScreen> {
  List<Student> studentsList = [];
  List<Course> courseList = [];

  String? selectedstudentCode;
  String? selectedcourseCode;
  TextEditingController examPointController = TextEditingController();
  Future<void> _loadStudents() async {
    final students = await fetchStudents();
    setState(() {
      studentsList = students;
      if (studentsList.isNotEmpty) {
        selectedstudentCode = studentsList[0].studentCode;
      }
    });
  }

  Future<void> _loadCourses() async {
    final courses = await fetchCourse();
    setState(() {
      courseList = courses;
      if (courseList.isNotEmpty) {
        selectedcourseCode = courseList[0].courseCode;
      }
    });
  }

  @override
  void initState() {
    print("initState"); // for test
    super.initState();
    _loadStudents();
    _loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Exam Result'),
        actions: [
          IconButton(
            onPressed: () async {
              if (selectedstudentCode == null ||
                  selectedcourseCode == null ||
                  examPointController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('กรุณากรอกข้อมูลให้ครบถ้วน')),
                );
                return;
              }

              try {
                int rt = await addExamResult(
                
                     selectedstudentCode!,
                     selectedcourseCode!,
                     examPointController.text,
                  
                );
                if (rt != 0) {
                  Navigator.pop(context);
                }
              } catch (e) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Error: $e')));
              }
            },
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Dropdown เลือกนักเรียน
            DropdownButtonFormField<String>(
              value: selectedstudentCode,
              decoration: const InputDecoration(
                labelText: 'Student',
                border: OutlineInputBorder(),
              ),
              items: studentsList.map((Student student) {
                return DropdownMenuItem<String>(
                  value: student.studentCode,
                  child: Text('${student.studentCode} - ${student.studentName}'),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  selectedstudentCode = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // Dropdown เลือกรายวิชา
            DropdownButtonFormField<String>(
              value: selectedcourseCode,
              decoration: const InputDecoration(
                labelText: 'Course',
                border: OutlineInputBorder(),
              ),
              items: courseList.map((Course course) {
                return DropdownMenuItem<String>(
                  value: course.courseCode,
                  child: Text('${course.courseCode} - ${course.courseName}'),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  selectedcourseCode = value;
                });
              },
            ),
            const SizedBox(height: 16),

            // TextField คะแนน
            TextField(
              controller: examPointController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Exam Point',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<int> addExamResult(String studentCode, String courseCode, String examPoint) async {
  final response = await http.post(
    Uri.parse('http://${ipA}:80/api/examresult.php'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'student_id': studentCode,
      'course_id': courseCode,
      'point': examPoint,
    }),
  );
  if (response.statusCode == 200) {
    // If the server did return a 200 OK response,
    // then parse the JSON.
    return response.statusCode;
  } else {
    // If the server did not return a 200 OK response,
    // then throw an exception.
    print('id : ${studentCode}');
    print('courseCode : ${courseCode}');
    print('examPoint : ${examPoint}');
    print("Status: ${response.statusCode}");
    print("Body: ${response.body}");
    throw Exception('Failed to update exam.');
  }
}

Future<List<Student>> fetchStudents() async {
  final response = await http.get(
    Uri.parse('http://${ipA}:80/api/student.php'),
  );

  if (response.statusCode == 200) {
    // ใช้ compute เพื่อแปลง JSON ใน isolate แยก (ทำงาน background)
    return compute(parseStudents, response.body);
  } else {
    throw Exception('Failed to load Student');
  }
}

// ฟังก์ชันแปลง JSON String → List<Student>
List<Student> parseStudents(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Student>((json) => Student.fromJson(json)).toList();
}

Future<List<Course>> fetchCourse() async {
  final response = await http.get(
    Uri.parse('http://$ipA:80/api/course.php'), // ✅ แก้จาก student.php
  );

  if (response.statusCode == 200) {
    // ใช้ compute เพื่อแปลง JSON ใน isolate แยก (ทำงาน background)
    return compute(parseCourse, response.body);
  } else {
    
    throw Exception('Failed to load Course (Status: ${response.statusCode})');
  }
}

// ฟังก์ชันแปลง JSON String → List<Course>
List<Course> parseCourse(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Course>((json) => Course.fromJson(json)).toList();
}