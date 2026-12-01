import 'dart:convert';
import 'package:flutter/services.dart';
import '../models/project.dart';

class ProjectService {
  final List<String> _projectFiles = [
    'assets/projects/python_password_generator.json',
    'assets/projects/html_portfolio_page.json',
    'assets/projects/cyber_caesar_cipher.json',
    'assets/projects/python_todo_manager.json',
    'assets/projects/python_file_organizer.json',
    'assets/projects/js_quiz_app.json',
    'assets/projects/cyber_password_analyzer.json',
    'assets/projects/python_web_scraper.json',
    'assets/projects/python_quiz_game.json',
    'assets/projects/cyber_port_scanner.json',
    'assets/projects/cyber_log_analyzer.json',
    'assets/projects/web_landing_page.json',
    'assets/projects/web_weather_dashboard.json',
    'assets/projects/web_node_api.json',
    'assets/projects/sys_c_calculator.json',
    'assets/projects/sys_java_grades.json',
    'assets/projects/sys_cpp_game.json',
    'assets/projects/sys_go_task_runner.json',
    'assets/projects/python_ml_iris.json',
    'assets/projects/python_stock_visualizer.json',
    'assets/projects/cyber_sql_lab.json',
    'assets/projects/cyber_secure_messaging.json',
    'assets/projects/web_crypto_tracker.json',
    'assets/projects/web_markdown_blog.json',
    'assets/projects/sys_c_shell.json',
    'assets/projects/sys_python_sniffer.json',
  ];

  Future<List<Project>> fetchProjects() async {
    final List<Project> projects = [];

    for (var file in _projectFiles) {
      try {
        final String jsonString = await rootBundle.loadString(file);
        final Map<String, dynamic> decoded = json.decode(jsonString);
        projects.add(Project.fromJson(decoded));
      } catch (e) {
        print('Error loading project file $file: $e');
      }
    }

    print('Loaded ${projects.length} projects from local JSON');
    return projects;
  }
}
