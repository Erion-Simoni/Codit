import 'dart:io';
import 'dart:convert';

void main() {
  final dir = Directory('assets/courses');
  for (var file in dir.listSync()) {
    if (file.path.endsWith('.json')) {
      try {
        json.decode(File(file.path).readAsStringSync());
      } catch (e) {
        print('FILE ERROR: ${file.path}');
        print(e);
      }
    }
  }
}
