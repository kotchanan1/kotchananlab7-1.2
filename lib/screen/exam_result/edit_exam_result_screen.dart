import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab7/model/student_model.dart';

String ipA = '192.168.31.33'; // ipconf

class EditExamresultScreen extends StatefulWidget {
  final ExamResult? examResult;
  const EditExamresultScreen({super.key, this.examResult});

  @override
  State<EditExamresultScreen> createState() => _EditExamresultScreenState();
}

class _EditExamresultScreenState extends State<EditExamresultScreen> {
  ExamResult? examResult;

  TextEditingController pointController = TextEditingController();
  TextEditingController courseController = TextEditingController();
  TextEditingController studentController = TextEditingController();

  @override
  void initState() {
    print("initState");
    super.initState();
    examResult = widget.examResult!;
    studentController.text = examResult!.studentId;
    courseController.text = examResult!.studentName;
    pointController.text = examResult!.examPoint;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Edit Exam Result"),
        actions: [
          IconButton(
            onPressed: () async {
              int rt = await updateExamResult(
                examResult!.studentId,
                examResult!.studentName,
                pointController.text,
                examResult!.courseId,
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
              controller: studentController,
              enabled: false,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Student Id',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: courseController,
              enabled: false,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Course Id',
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: pointController,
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

Future<int> updateExamResult(
  String studentId,
  String studentName,
  String examPoint,
  String courseId,
) async {
  final response = await http.put(
    Uri.parse(
      'http://$ipA:80/api/examresult.php?student_code=$studentId&course_id=$courseId',
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'student_id': studentId,
      'student_name': studentName,
      'point': examPoint,
    }),
  );
  print('id : ${studentId}');
  print('courseid : ${courseId}');
  print('examPoint : ${examPoint}');
  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to update exam result.');
  }
}