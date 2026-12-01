import 'dart:io';

void main() {
  final file = File('assets/courses/typescript_full_course.json');
  String text = file.readAsStringSync();
  
  final regex = RegExp(r'\]\s*\}\s*\]\s*\[\s*\{\s*"id":\s*"typescript_full_course_part_\d+",\s*"modules":\s*\[');
  
  text = text.replaceAll(regex, ',');
  
  file.writeAsStringSync(text);
  print('Fixed!');
}
