import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:lab7/model/student_model.dart';
import 'package:http/http.dart' as http;

String ipA = '192.168.31.33'; // ipconf

class EditCourseScreen extends StatefulWidget {
  final Course? course;
  const EditCourseScreen({super.key, this.course});
  
  @override
  State<EditCourseScreen> createState() => _EditCourseScreenState();
}

class _EditCourseScreenState extends State<EditCourseScreen> {
  Course? course;
  TextEditingController nameController = TextEditingController();
  TextEditingController codeController = TextEditingController();
  TextEditingController creditController = TextEditingController(); // ✅ เปลี่ยนเป็น TextEditingController
  
  @override
  void initState() {
    print("initState");
    super.initState();
    course = widget.course!;
    codeController.text = course!.courseId;
    nameController.text = course!.courseName;
    creditController.text = course!.courseCredit; // ✅ ใส่ค่า credit
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Course"), // ✅ แก้จาก "Edit Student"
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await updateCourse( // ✅ แก้จาก updateStudent
                Course(
                  courseId: course!.courseId,
                  courseName: nameController.text,
                  courseCredit: creditController.text, // ✅ เปลี่ยนเป็น creditController.text
                ),
              );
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
              enabled: false,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Code', // ✅ แก้จาก 'Student Id'
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Name', // ✅ แก้จาก 'Student Name'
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

// ✅ แก้ฟังก์ชันให้เป็น updateCourse แทน updateStudent
Future<int> updateCourse(Course course) async {
  final response = await http.put(
    Uri.parse('http://$ipA:80/api/course.php?course_key=${course.courseId}'), // ✅ แก้ endpoint
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'course_id': course.courseId,       // ✅ แก้ field names
      'course_name': course.courseName,
      'course_credit': course.courseCredit,
    }),
  );
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to update course.');
  }
}