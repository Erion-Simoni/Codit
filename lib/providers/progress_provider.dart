import 'package:flutter/material.dart';
import '../models/course.dart';
import '../services/progress_service.dart';

class ProgressProvider extends ChangeNotifier {
  Map<String, double> _progress = {};
  Set<String> _completedLessons = {};
  Map<String, DateTime> _completionTimestamps = {}; // lessonTitle: timestamp

  Map<String, double> get progress => _progress;
  Set<String> get completedLessons => _completedLessons;
  Map<String, DateTime> get completionTimestamps => _completionTimestamps;

  void updateProgress(String courseId, double percent) {
    _progress[courseId] = percent;
    notifyListeners();
  }

  void markLessonCompleted(String lessonIdOrTitle) {
    _completedLessons.add(lessonIdOrTitle);
    _completionTimestamps[lessonIdOrTitle] = DateTime.now();
    notifyListeners();
  }

  bool isLessonCompleted(String identifier) {
    return _completedLessons.contains(identifier);
  }

  double getCourseProgress(Course course) {
    int totalLessons = 0;
    int completedCount = 0;
    
    for (var module in course.modules) {
      totalLessons += module.lessons.length;
      for (var lesson in module.lessons) {
        if (isLessonCompleted(lesson.id) || isLessonCompleted(lesson.title)) {
          completedCount++;
        }
      }
    }
    
    return totalLessons > 0 ? completedCount / totalLessons : 0.0;
  }

  // --- NEW FUNCTIONALITY FOR HOME PAGE ---

  int getStreak() {
    if (_completionTimestamps.isEmpty) return 0;
    
    final dates = _completionTimestamps.values
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet()
        .toList();
    dates.sort((a, b) => b.compareTo(a)); // Newest first
    
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    
    if (!dates.contains(today) && !dates.contains(yesterday)) return 0;
    
    int streak = 0;
    DateTime currentDay = dates.contains(today) ? today : yesterday;
    
    while (dates.contains(currentDay)) {
      streak++;
      currentDay = currentDay.subtract(const Duration(days: 1));
    }
    
    return streak;
  }

  List<Course> getRecentCourses(List<Course> allCourses) {
    // A course is "recent" if it has some progress but is not necessarily 100%
    // and we sort by the most recent completion timestamp of any lesson in that course.
    
    final List<MapEntry<Course, DateTime>> courseLastActive = [];
    
    for (var course in allCourses) {
      DateTime? latest;
      bool hasProgress = false;
      
      for (var module in course.modules) {
        for (var lesson in module.lessons) {
          final ts = _completionTimestamps[lesson.title] ?? _completionTimestamps[lesson.id];
          if (ts != null) {
            hasProgress = true;
            if (latest == null || ts.isAfter(latest)) {
              latest = ts;
            }
          }
        }
      }
      
      if (hasProgress && latest != null) {
        courseLastActive.add(MapEntry(course, latest));
      }
    }
    
    courseLastActive.sort((a, b) => b.value.compareTo(a.value));
    return courseLastActive.map((e) => e.key).take(2).toList();
  }

  int getWeeklyLearningMinutes() {
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));
    
    int completedThisWeek = 0;
    _completionTimestamps.forEach((id, ts) {
      if (ts.isAfter(oneWeekAgo)) {
        completedThisWeek++;
      }
    });
    
    // Estimating 15 minutes per lesson
    return completedThisWeek * 15;
  }

  int getTotalPoints() {
    // 10 points per completed lesson
    return _completedLessons.length * 10;
  }

  int getCompletedLessonsCount() {
    return _completedLessons.length;
  }

  String getLastLessonTitle(Course course) {
    // Returns the title of the last completed lesson in this course
    DateTime? latest;
    String title = 'Getting Started';
    
    for (var module in course.modules) {
      for (var lesson in module.lessons) {
        final ts = _completionTimestamps[lesson.title] ?? _completionTimestamps[lesson.id];
        if (ts != null) {
          if (latest == null || ts.isAfter(latest)) {
            latest = ts;
            title = lesson.title;
          }
        }
      }
    }
    return title;
  }

  Future<void> loadProgress(String userId) async {
    final service = ProgressService();
    final fetchedProgress = await service.fetchProgress(userId);
    _progress = fetchedProgress;
    notifyListeners();
  }
}
