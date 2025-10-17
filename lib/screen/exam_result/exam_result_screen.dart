import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:lab7_103/model/student.dart';
import 'package:lab7_103/model/course.dart';
import 'package:lab7_103/model/exam_result.dart';
import 'package:lab7_103/screen/exam_result/add_exam_result_screen.dart';
import 'package:lab7_103/screen/exam_result/edit_exam_result_screen.dart';

String ipA = '10.10.50.95'; // ipconf


class ExamresultScreen extends StatefulWidget {
  static const routeName = '/examresult';
  const ExamresultScreen({super.key});

  @override
  State<StatefulWidget> createState() => _ExamresultScreenState();
}

class _ExamresultScreenState extends State<ExamresultScreen> {
  late Future<List<Course>> courseFuture;
  Future<List<ExamResult>>? examResultFuture; // ✅ เริ่มต้นเป็น null
  
  List<Course> courseList = [];
  String? selectedcourseCode; // ✅ Course ที่เลือกจาก Dropdown
  bool isLoadingCourse = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  // โหลดรายวิชาทั้งหมด
  Future<void> _loadCourses() async {
    try {
      courseFuture = fetchCourse();
      final courses = await courseFuture;
      setState(() {
        courseList = courses;
        isLoadingCourse = false;
        // ตั้งค่า default เป็น course แรก (ถ้ามี)
        if (courseList.isNotEmpty) {
          selectedcourseCode = courseList[0].courseCode;
          _loadExamResults(selectedcourseCode!);
        }
      });
    } catch (e) {
      setState(() {
        isLoadingCourse = false;
      });
      print('Error loading courses: $e');
    }
  }

  // โหลดผลสอบตาม course_id
  void _loadExamResults(String courseCode) {
    setState(() {
      examResultFuture = fetchExamResultByCourse(courseCode);
    });
  }

  void _refreshData() {
    if (selectedcourseCode != null) {
      _loadExamResults(selectedcourseCode!);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Exam Result"),
        actions: [
          IconButton(
            onPressed: () async {
              // TODO: ไปหน้า Add ExamResult
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddExamresultScreen(),
                ),
              );
              _refreshData();
              
              // แสดง Snackbar แทนถ้ายังไม่มีหน้า Add
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('ยังไม่มีหน้าเพิ่มผลสอบ'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            icon: const Icon(Icons.add),
          ),
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          // ส่วน Dropdown เลือก Course
          Container(
            padding: const EdgeInsets.all(16.0),
            decoration: BoxDecoration(
              color: Colors.teal.withAlpha(50),
            ),
            child: isLoadingCourse
                ? const Center(child: CircularProgressIndicator())
                : courseList.isEmpty
                    ? const Center(child: Text('ไม่มีรายวิชา'))
                    : Row(
                        children: [
                          const Icon(Icons.book, color: Colors.teal),
                          const SizedBox(width: 10),
                          const Text(
                            'เลือกรายวิชา: ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: selectedcourseCode,
                              isExpanded: true,
                              decoration: const InputDecoration(
                                border: OutlineInputBorder(),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                                filled: true,
                                fillColor: Colors.white,
                              ),
                              items: courseList.map((Course course) {
                                return DropdownMenuItem<String>(
                                  value: course.courseCode,
                                  child: Text(
                                    '${course.courseCode} - ${course.courseName}',
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (String? newValue) {
                                if (newValue != null) {
                                  setState(() {
                                    selectedcourseCode = newValue;
                                  });
                                  _loadExamResults(newValue); // ✅ โหลดข้อมูลใหม่
                                }
                              },
                            ),
                          ),
                        ],
                      ),
          ),

          // ส่วนแสดงผลสอบ
          Expanded(
            child: examResultFuture == null
                ? const Center(
                    child: Text('กรุณาเลือกรายวิชา'),
                  )
                : FutureBuilder<List<ExamResult>>(
                    future: examResultFuture,
                    builder: (context, snapshot) {
                      // กำลังโหลด
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }

                      // มีข้อมูล
                      if (snapshot.hasData) {
                        final results = snapshot.data!;
                        
                        if (results.isEmpty) {
                          return const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.inbox, size: 80, color: Colors.grey),
                                SizedBox(height: 16),
                                Text(
                                  'ไม่มีข้อมูลผลสอบ',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }

                        return Column(
                          children: [
                            // Header
                            Container(
                              padding: const EdgeInsets.all(12.0),
                              decoration: BoxDecoration(
                                color: Colors.teal.withAlpha(100),
                              ),
                              child: Row(
                                children: [
                                  Text(
                                    'Total ${results.length} items',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // List ผลสอบ
                            Expanded(
                              child: ListView.separated(
                                padding: const EdgeInsets.all(8.0),
                                itemCount: results.length,
                                itemBuilder: (context, index) {
                                  final result = results[index];

                                  return ListTile(
                                    // title: Text(result.studentCode),
                                    subtitle: Text(
                                      'รหัส: ${result.studentCode} | คะแนน: ${result.examScore}',
                                    ),
                                    trailing: Wrap(
                                      children: [
                                        IconButton(
                                          onPressed: () async {
                                            // TODO: ไปหน้า Edit ExamResult
                                            await Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => EditExamresultScreen(
                                                  examResult: result,
                                                ),
                                              ),
                                            );
                                            _refreshData();
                                            
                                            // แสดง Snackbar แทนถ้ายังไม่มีหน้า Edit
                                            ScaffoldMessenger.of(context).showSnackBar(
                                              const SnackBar(
                                                content: Text('ยังไม่มีหน้าแก้ไขผลสอบ'),
                                                duration: Duration(seconds: 2),
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.edit),
                                        ),
                                        IconButton(
                                          onPressed: () async {
                                            await showDialog(
                                              context: context,
                                              builder: (BuildContext context) =>
                                                  AlertDialog(
                                                title: const Text('Confirm Delete'),
                                                content: Text(
                                                  "Do you want to delete exam result of: ${result.studentCode}?",
                                                ),
                                                actions: <Widget>[
                                                  TextButton(
                                                    style: TextButton.styleFrom(
                                                      foregroundColor: Colors.white,
                                                      backgroundColor: Colors.redAccent,
                                                    ),
                                                    onPressed: () async {
                                                      try {
                                                        await deleteExamResult(result);
                                                        Navigator.pop(context);
                                                        _refreshData();
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            const SnackBar(
                                                              content: Text('ลบข้อมูลสำเร็จ'),
                                                              backgroundColor: Colors.green,
                                                            ),
                                                          );
                                                        }
                                                      } catch (e) {
                                                        Navigator.pop(context);
                                                        if (context.mounted) {
                                                          ScaffoldMessenger.of(context).showSnackBar(
                                                            SnackBar(
                                                              content: Text('เกิดข้อผิดพลาด: $e'),
                                                              backgroundColor: Colors.red,
                                                            ),
                                                          );
                                                        }
                                                      }
                                                    },
                                                    child: const Text('Delete'),
                                                  ),
                                                  TextButton(
                                                    style: TextButton.styleFrom(
                                                      foregroundColor: Colors.white,
                                                      backgroundColor: Colors.blueGrey,
                                                    ),
                                                    onPressed: () {
                                                      Navigator.pop(context);
                                                    },
                                                    child: const Text('Close'),
                                                  ),
                                                ],
                                              ),
                                            );
                                          },
                                          icon: const Icon(Icons.delete),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                separatorBuilder: (context, index) =>
                                    const Divider(),
                              ),
                            ),
                          ],
                        );
                      }

                      // Error
                      if (snapshot.hasError) {
                        return Center(
                          child: Padding(
                            padding: const EdgeInsets.all(20.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(
                                  Icons.error_outline,
                                  size: 60,
                                  color: Colors.red,
                                ),
                                const SizedBox(height: 20),
                                const Text(
                                  'เกิดข้อผิดพลาด',
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text('${snapshot.error}'),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: _refreshData,
                                  child: const Text('ลองอีกครั้ง'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      return const Center(child: CircularProgressIndicator());
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// ✅ ฟังก์ชันดึงรายวิชาทั้งหมด
Future<List<Course>> fetchCourse() async {
  final response = await http.get(
    Uri.parse('http://$ipA:80/api/course.php'),
  );

  if (response.statusCode == 200) {
    return compute(parseCourse, response.body);
  } else {
    throw Exception('Failed to load Course (Status: ${response.statusCode})');
  }
}

List<Course> parseCourse(String responseBody) {
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<Course>((json) => Course.fromJson(json)).toList();
}

// ✅ ฟังก์ชันดึงผลสอบตาม course_id
Future<List<ExamResult>> fetchExamResultByCourse(String courseCode) async {
  final response = await http.get(
    Uri.parse('http://$ipA:80/api/examresult.php?course_id=$courseCode'), // ✅ ส่ง course_id
  );

  if (response.statusCode == 200) {
    return compute(parseExamResult, response.body);
  } else {
    throw Exception('Failed to load ExamResult (Status: ${response.statusCode})');
  }
}

List<ExamResult> parseExamResult(String responseBody){
  final parsed = jsonDecode(responseBody).cast<Map<String, dynamic>>();
  return parsed.map<ExamResult>((json) => ExamResult.fromJson(json)).toList();
}

// ✅ ฟังก์ชันลบผลสอบ
Future<int> deleteExamResult(ExamResult examResult) async {
  final response = await http.delete(
    Uri.parse(
      'http://$ipA:80/api/examresult.php?student_id=${examResult.studentCode}&course_id=${examResult.courseCode}',
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to delete exam result (Status: ${response.statusCode})');
  }
}