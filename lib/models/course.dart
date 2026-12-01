import 'lesson.dart';

class Module {
  final String id;
  final String title;
  final List<Lesson> lessons;

  Module({
    required this.id,
    required this.title,
    required this.lessons,
  });
}

class Course {
  final String id;
  final String title;
  final String path;
  final String level;
  final List<Module> modules;
  final String description;
  final String? imagePath;

  Course({
    required this.id,
    required this.title,
    required this.path,
    required this.level,
    required this.modules,
    this.description = '',
    this.imagePath,
  });
}
