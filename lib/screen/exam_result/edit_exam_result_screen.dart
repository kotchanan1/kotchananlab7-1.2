import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab7_103/model/student.dart';
import 'package:lab7_103/model/exam_result.dart';
// import 'package:lab7_103/model/exam_result.dart';

String ipA = '10.10.50.95'; // ipconf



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
    studentController.text = examResult!.studentCode;
    courseController.text = examResult!.courseCode;
    pointController.text = examResult!.examScore;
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
                examResult!.studentCode,
                examResult!.courseCode,
                pointController.text,
                examResult!.examScore,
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
  String studentCode,
  String courseCode,
  String examPoint,
  String examScore,
) async {
  final response = await http.put(
    Uri.parse(
      'http://$ipA:80/api/examresult.php?student_code=$studentCode&course_id=$examScore',
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
    body: jsonEncode(<String, String>{
      'student_id': studentCode,
      'student_name': courseCode,
      'point': examPoint,
    }),
  );
  print('id : ${studentCode}');
  print('examScore : ${examScore}');
  print('examPoint : ${examPoint}');
  print("Status: ${response.statusCode}");
  print("Body: ${response.body}");
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to update exam result.');
  }
}