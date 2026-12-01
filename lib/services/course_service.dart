import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/course.dart';
import '../models/lesson.dart';

class CourseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const Map<String, String> _iconMapping = {
    // IT Courses
    'it_beginner': 'assets/icons/it_begginer_icon.png',
    'it_advanced': 'assets/icons/it_advanced_icon.png',
    'it_expert': 'assets/icons/it_expert_icon.png',

    // Cybersecurity Courses
    'cybersecurity_beginner':
        'assets/icons/cybersecurity beginner course icon.png',
    'cybersecurity_advanced':
        'assets/icons/cybersecurity advanced course icon.png',
    'cybersecurity_expert': 'assets/icons/cybersecurity expert course icon.png',

    // Other Courses
    'python_full_course': 'assets/icons/Python full course icon.png',
    'c_full_course': 'assets/icons/c courses icon.png',
    'python_cybersecurity_expert': 'assets/icons/Python full course icon.png',
    'javascript_full_course': 'assets/icons/javascript full course icon.png',
    'javascript_web_dev_expert': 'assets/icons/javascript full course icon.png',
    'javascript_cybersecurity': 'assets/icons/javascript full course icon.png',
    'nodejs_backend_beginner': 'assets/icons/node.js course icon.png',
    'csharp_full_course': 'assets/icons/Python full course icon.png',
    'csharp_game_course': 'assets/icons/Python full course icon.png',
    'c_cybersecurity': 'assets/icons/c courses icon.png',
    'c_os_dev': 'assets/icons/c courses icon.png',
    'cpp_complete_course': 'assets/icons/c courses icon.png',
    'cpp_game_development': 'assets/icons/c courses icon.png',
    'cpp_game_engine_specialization': 'assets/icons/c courses icon.png',
    'cpp_databases_specialization': 'assets/icons/c courses icon.png',
    'cpp_ai_specialization': 'assets/icons/c courses icon.png',
    'html_full_course': 'assets/icons/javascript full course icon.png',
    'css_full_course': 'assets/icons/javascript full course icon.png',
    'java_full_course': 'assets/icons/Python full course icon.png',
    'rust_full_course': 'assets/icons/Python full course icon.png',
    'go_full_course': 'assets/icons/Python full course icon.png',
    'swift_full_course': 'assets/icons/Python full course icon.png',
    'course_assembly': 'assets/icons/assembly_icon.png',
    'php_full_course': 'assets/icons/php_icon.png',
    'typescript_full_course': 'assets/icons/typescript_icon.png',
  };

  String? _getIconForCourse(String id, String? existingPath) {
    if (existingPath != null && existingPath.isNotEmpty) return existingPath;
    return _iconMapping[id];
  }

  Future<List<Course>> fetchCourses() async {
    // Try Firestore first
    try {
      final snapshot = await _db.collection('courses').get();
      if (snapshot.docs.isNotEmpty) {
        return snapshot.docs.map((doc) {
          final data = doc.data();
          final courseId = doc.id;
          return Course(
            id: courseId,
            title: data['title'] ?? '',
            path: data['path'] ?? '',
            level: data['level'] ?? '',
            description: data['description'] ?? '',
            imagePath: _getIconForCourse(courseId, data['imagePath']),
            modules: (data['modules'] as List<dynamic>? ?? []).map((m) {
              return Module(
                id: m['id'] ?? '',
                title: m['title'] ?? '',
                lessons: (m['lessons'] as List<dynamic>? ?? []).map((l) {
                  return Lesson(
                    id: l['id'] ?? '',
                    title: l['title'] ?? '',
                    summary: l['summary'] ?? '',
                    resources:
                        (l['resources'] as List<dynamic>? ?? []).map((r) {
                      return Resource(
                        type: r['type'] ?? '',
                        title: r['title'] ?? '',
                        url: r['url'] ?? '',
                        description: r['description'] ?? '',
                      );
                    }).toList(),
                    quiz: (l['quiz'] as List<dynamic>? ?? []).map((q) {
                      return Quiz(
                        question: q['question'] ?? '',
                        options: List<String>.from(q['options'] ?? []),
                        answer: q['answer'] ?? '',
                      );
                    }).toList(),
                    handsOn: l['hands_on'] != null
                        ? HandsOnTask(
                            type: l['hands_on']['type'] ?? '',
                            description: l['hands_on']['description'] ?? '',
                          )
                        : null,
                  );
                }).toList(),
              );
            }).toList(),
          );
        }).toList();
      }
    } catch (e) {
      print('Firestore fetch failed: $e');
    }

    // Fallback: load from local asset
    try {
      final List<String> _courseFiles = [
        'assets/courses/it_beginner.json',
        'assets/courses/it_advanced.json',
        'assets/courses/it_expert.json',
        'assets/courses/cybersecurity_beginner.json',
        'assets/courses/cybersecurity_advanced.json',
        'assets/courses/cybersecurity_expert.json',
        'assets/courses/python_full_course.json',
        'assets/courses/C_full_course.json',
        'assets/courses/python_cybersecurity.json',
        'assets/courses/Javascript_core_course.json',
        'assets/courses/javascript_web_development.json',
        'assets/courses/javascript_cyber.json',
        'assets/courses/Node_js_course.json',
        'assets/courses/c_for_OS_developmetn.json',
        'assets/courses/csharp_full_course.json',
        'assets/courses/csharp_game_development.json',
        'assets/courses/c_for_cybersecurity_course.json',
        'assets/courses/cplusplus_full_course.json',
        'assets/courses/cplusplus_for_game_development.json',
        'assets/courses/cplusplus_for_game_engine.json',
        'assets/courses/cplusplus_for_databases.json',
        'assets/courses/cplusplus_for_ai.json',
        'assets/courses/html_full_course.json',
        'assets/courses/css_full_course.json',
        'assets/courses/java_full_course.json',
        'assets/courses/rust_full_course.json',
        'assets/courses/go_full_course.json',
        'assets/courses/swift_full_course.json',
        'assets/courses/assembly_full_course.json',
        'assets/courses/php_full_course.json',
        'assets/courses/typescript_full_course.json',
      ];
      final List<dynamic> jsonData = [];
      for (var file in _courseFiles) {
        try {
          final String jsonString = await rootBundle.loadString(file);
          final decoded = json.decode(jsonString);
          if (decoded is List) {
            jsonData.addAll(decoded);
          } else if (decoded is Map) {
            jsonData.add(decoded);
          }
        } catch (e) {
          print('Error loading $file: $e');
        }
      }
      print('Loaded ${jsonData.length} courses from local JSON');
      return jsonData.map((course) {
        final courseId = course['id'] ?? '';
        return Course(
          id: courseId,
          title: course['title'] ?? '',
          path: course['path'] ?? '',
          level: course['level'] ?? '',
          description: course['description'] ?? '',
          imagePath: _getIconForCourse(courseId, course['imagePath']),
          modules: (course['modules'] as List<dynamic>? ?? []).map((m) {
            return Module(
              id: m['id'] ?? '',
              title: m['title'] ?? '',
              lessons: (m['lessons'] as List<dynamic>? ?? []).map((l) {
                return Lesson(
                  id: l['id'] ?? '',
                  title: l['title'] ?? '',
                  summary: l['summary'] ?? '',
                  resources: (l['resources'] as List<dynamic>? ?? []).map((r) {
                    return Resource(
                      type: r['type'] ?? '',
                      title: r['title'] ?? '',
                      url: r['url'] ?? '',
                      description: r['description'] ?? '',
                    );
                  }).toList(),
                  quiz: (l['quiz'] as List<dynamic>? ?? []).map((q) {
                    return Quiz(
                      question: q['question'] ?? '',
                      options: List<String>.from(q['options'] ?? []),
                      answer: q['answer'] ?? '',
                    );
                  }).toList(),
                  handsOn: l['hands_on'] != null
                      ? HandsOnTask(
                          type: l['hands_on']['type'] ?? '',
                          description: l['hands_on']['description'] ?? '',
                        )
                      : null,
                );
              }).toList(),
            );
          }).toList(),
        );
      }).toList();
    } catch (e) {
      print('JSON loading failed: $e');
      return [];
    }
  }
}
