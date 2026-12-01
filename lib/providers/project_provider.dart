import 'package:flutter/material.dart';
import '../models/project.dart';
import '../services/project_service.dart';

class ProjectProvider extends ChangeNotifier {
  List<Project> _projects = [];
  final Set<String> _completedSteps = {};
  bool _isLoading = true;

  List<Project> get projects => _projects;
  bool get isLoading => _isLoading;
  Set<String> get completedSteps => _completedSteps;

  ProjectProvider() {
    _loadProjects();
  }

  Future<void> _loadProjects() async {
    _isLoading = true;
    notifyListeners();

    final service = ProjectService();
    _projects = await service.fetchProjects();

    _isLoading = false;
    notifyListeners();
  }

  void markStepCompleted(String stepId) {
    _completedSteps.add(stepId);
    notifyListeners();
  }

  bool isStepCompleted(String stepId) {
    return _completedSteps.contains(stepId);
  }

  double getProjectProgress(Project project) {
    if (project.steps.isEmpty) return 0.0;
    int completedCount = 0;
    for (var step in project.steps) {
      if (isStepCompleted(step.id)) {
        completedCount++;
      }
    }
    return completedCount / project.steps.length;
  }
}
