import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lab7_103/model/course.dart';
// import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lab7_103/model/student.dart';
import 'package:lab7_103/model/course.dart';

String ipA = '10.10.50.95'; // ipconf


///

class AddCourseScreen extends StatefulWidget {
  const AddCourseScreen({super.key});
  @override
  State<AddCourseScreen> createState() => _AddCourseScreenState();
}

class _AddCourseScreenState extends State<AddCourseScreen> {
  Course? course;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController creditController = TextEditingController();
  @override
  void initState() {
    print("initState"); // for test
    course = Course(courseCode: "", courseName: "",credit:"" );
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add course'),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await addCourse(
                Course(
                  courseCode: codeController.text,
                  courseName: nameController.text,
                  credit: creditController.text,
                ),
              );
              print(rt);
              if (rt != 0) {
                Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.save),
          ),
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(5.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            TextField(
              controller: codeController,
              enabled: true,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Coures Code',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Name',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: creditController, // ✅ เปลี่ยนเป็น TextField
              keyboardType: TextInputType.number, // ✅ แสดงคีย์บอร์ดตัวเลข
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Credit (หน่วยกิต)',
                hintText: 'กรอกจำนวนหน่วยกิต เช่น 3',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<int> addCourse(Course course) async { 
  final response = await http.post(
    Uri.parse('http://${ipA}:80/api/course.php'),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_code': course.courseCode,
      'course_name': course.courseName,
      'credit': course.credit,
    }), 
  );
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to delete course (Status: ${response.statusCode})');
  }
 
}