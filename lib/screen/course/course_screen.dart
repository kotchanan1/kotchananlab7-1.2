import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:lab7_103/screen/course/add_course_screen.dart';
import 'package:lab7_103/screen/course/edit_course_screen.dart';
import 'package:lab7_103/model/course.dart';

String ipA = '10.10.50.95'; // ipconf





class CourseScreen extends StatefulWidget {
  static const routeName = '/course';
  const CourseScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return _CourseScreenState();
  }
}

class _CourseScreenState extends State<CourseScreen> {
  late Future<List<Course>> course;

  @override
  void initState() {
    print("initState");
    super.initState();
    course = fetchCourse();
  }

  void _refreshData() {
    setState(() {
      print("setState");
      course = fetchCourse();
    });
  }

  @override
  Widget build(BuildContext context) {
    print("build");
    return Scaffold(
      appBar: AppBar(
        title: const Text('Course'),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AddCourseScreen()),
              );
            },
            icon: const Icon(Icons.add),
          )
        ],
      ),
      body: Center(
        child: FutureBuilder<List<Course>>(
          future: course,
          builder: (context, snapshot) {
            print("builder");
            print(snapshot.connectionState);

            // กำลังโหลดข้อมูล
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const CircularProgressIndicator();
            }

            // มีข้อมูลแล้ว
            if (snapshot.hasData) {
              return Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.all(5.0),
                    decoration: BoxDecoration(
                      color: Colors.teal.withAlpha(100),
                    ),
                    child: Row(
                      children: [Text('Total ${snapshot.data!.length} items')],
                    ),
                  ),
                  // List แสดงข้อมูล Course
                  Expanded(
                    child: snapshot.data!.isNotEmpty
                        ? ListView.separated(
                            itemCount: snapshot.data!.length,
                            itemBuilder: (context, index) {
                              return ListTile(
                                title: Text(snapshot.data![index].courseName),
                                subtitle: Text(
                                  '${snapshot.data![index].courseCode} - ${snapshot.data![index].credit} หน่วยกิต',
                                ),
                                trailing: Wrap(
                                  children: [
                                    IconButton(
                                      onPressed: () {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                EditCourseScreen(
                                              course: snapshot.data![index],
                                            ),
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
                                              "Do you want to delete: ${snapshot.data![index].courseCode}?",
                                            ),
                                            actions: <Widget>[
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.white,
                                                  backgroundColor:
                                                      Colors.redAccent,
                                                ),
                                                onPressed: () async {
                                                  await deleteCourse(
                                                    snapshot.data![index],
                                                  );
                                                  setState(() {
                                                    course = fetchCourse();
                                                  });
                                                  Navigator.pop(context);
                                                },
                                                child: const Text('Delete'),
                                              ),
                                              TextButton(
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.white,
                                                  backgroundColor:
                                                      Colors.blueGrey,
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
                            separatorBuilder:
                                (BuildContext context, int index) =>
                                    const Divider(),
                          )
                        : const Center(child: Text('No items')),
                  ),
                ],
              );
            } else if (snapshot.hasError) {
              // กรณี error - แสดงรายละเอียด error
              return Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 60, color: Colors.red),
                    const SizedBox(height: 20),
                    Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _refreshData,
                      child: const Text('ลองใหม่'),
                    ),
                  ],
                ),
              );
            }

            // fallback กรณีไม่เข้าเงื่อนไขไหน
            return const CircularProgressIndicator();
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _refreshData,
        child: const Icon(Icons.refresh),
      ),
    );
  }
}

// ฟังก์ชันดึงข้อมูลจาก API
// ✅ แก้ไข: ต้องเรียก course.php ไม่ใช่ student.php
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

// ✅ แก้ไข: ต้องลบ course ไม่ใช่ student
Future<int> deleteCourse(Course course) async {
  final response = await http.delete(
    Uri.parse(
      'http://$ipA:80/api/course.php?course_id=${course.courseCode}',
    ),
    headers: <String, String>{
      'Content-Type': 'application/json; charset=UTF-8',
    },
  );
  if (response.statusCode == 200) {
    return response.statusCode;
  } else {
    throw Exception('Failed to delete course (Status: ${response.statusCode})');
  }
}