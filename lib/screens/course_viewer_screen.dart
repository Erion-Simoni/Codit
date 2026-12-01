import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../models/lesson.dart';
import '../providers/course_provider.dart';
import '../providers/progress_provider.dart';
import '../core/theme.dart';
import 'lesson_screen.dart';
import '../widgets/app_background.dart';


class CourseViewerScreen extends StatefulWidget {
  final String courseTitle;

  const CourseViewerScreen({super.key, required this.courseTitle});

  @override
  State<CourseViewerScreen> createState() => _CourseViewerScreenState();
}

class _CourseViewerScreenState extends State<CourseViewerScreen> {
  final Set<String> _readModuleIds = <String>{};
  final Set<String> _expandedModules = <String>{};
  late Course course;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  void _loadProgress() {
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    // Progress will be loaded from provider
  }

  bool _isLessonLocked(Course course, int moduleIndex, int lessonIndex) {
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    
    // First lesson of first module is always unlocked
    if (moduleIndex == 0 && lessonIndex == 0) return false;
    
    // Count total lessons before this one
    int lessonsBefore = 0;
    for (int i = 0; i < moduleIndex; i++) {
      lessonsBefore += course.modules[i].lessons.length;
    }
    lessonsBefore += lessonIndex;
    
    // Check if all previous lessons are completed
    int lessonCount = 0;
    for (int i = 0; i < course.modules.length; i++) {
      for (int j = 0; j < course.modules[i].lessons.length; j++) {
        if (lessonCount < lessonsBefore) {
          final lessonId = course.modules[i].lessons[j].id;
          final lessonTitle = course.modules[i].lessons[j].title;
          final isCompletedById = progressProvider.isLessonCompleted(lessonId);
          final isCompletedByTitle = progressProvider.isLessonCompleted(lessonTitle);
          final isCompleted = isCompletedById || isCompletedByTitle;
          
          if (!isCompleted) {
            return true; // This lesson is locked because previous lesson isn't completed
          }
        }
        lessonCount++;
      }
    }
    
    return false;
  }

  Future<void> _openModule(Course course, int moduleIndex) async {
    // Toggle module expansion
    final module = course.modules[moduleIndex];
    setState(() {
      if (_expandedModules.contains(module.id)) {
        _expandedModules.remove(module.id);
      } else {
        _expandedModules.add(module.id);
      }
    });
  }

  Future<void> _openLesson(Lesson lesson, int moduleIndex, int lessonIndex) async {
    final progressProvider = Provider.of<ProgressProvider>(context, listen: false);
    
    // Only open if lesson is not locked
    if (!_isLessonLocked(course, moduleIndex, lessonIndex)) {
      // Create lesson sequence for proper next/previous navigation
      List<Lesson> lessonSequence = [];
      
      // Build sequential lesson list
      for (var module in course.modules) {
        lessonSequence.addAll(module.lessons);
      }
      
      // Calculate the absolute index sequentially
      int currentLessonIndex = 0;
      for (int i = 0; i < moduleIndex; i++) {
        currentLessonIndex += course.modules[i].lessons.length;
      }
      currentLessonIndex += lessonIndex;
      
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => LessonScreen(
            lesson: lesson,
            lessonSequence: lessonSequence,
            currentIndex: currentLessonIndex,
          ),
        ),
      );
      
      // Refresh UI when returning to check for completion
      setState(() {});
    }
  }



  Color _getCourseColor(String path) {
    switch (path.toLowerCase()) {
      case 'python': return const Color(0xFF3776AB);
      case 'cybersecurity': return const Color(0xFF00D4AA);
      case 'it': return const Color(0xFF6C63FF);
      case 'javascript': return const Color(0xFFF7DF1E);
      case 'programming': return const Color(0xFF68A063);
      default: return kPrimary;
    }
  }

  double _getProgress(Course course) {
    return Provider.of<ProgressProvider>(context, listen: false).getCourseProgress(course);
  }

  @override
  Widget build(BuildContext context) {
    final courses = Provider.of<CourseProvider>(context).courses;
    course = courses.firstWhere(
      (c) => c.title == widget.courseTitle,
      orElse: () => Course(id: '', title: '', path: '', level: '', modules: []),
    );
    
    final courseColor = _getCourseColor(course.path);
    final modules = course.modules;

    if (course.modules.isEmpty) {
      return AppBackground(
        useSafeArea: false,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            title: Text(
              widget.courseTitle,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontFamily: 'JetBrains Mono',
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          body: Center(
            child: Text(
              'No modules found.',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurface,
                fontSize: 16,
              ),
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: AppBackground(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          children: [
            // Unified Custom Header
            Padding(
              padding: const EdgeInsets.only(top: 16, bottom: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Back button and Title Row
                  Row(
                    children: [
                      IconButton(
                        icon: Icon(Icons.arrow_back_ios, color: Theme.of(context).colorScheme.onSurface, size: 20),
                        onPressed: () => Navigator.pop(context),
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          widget.courseTitle,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.onSurface,
                            fontFamily: 'JetBrains Mono',
                            fontWeight: FontWeight.bold,
                            fontSize: 22,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Course Description
                  Text(
                    course.description.isNotEmpty 
                        ? course.description 
                        : 'Learn ${course.title} and master the core concepts with our comprehensive curriculum.',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Progress Section
                  Consumer<ProgressProvider>(
                    builder: (context, progressProvider, child) {
                      final progress = _getProgress(course);
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Course Progress',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.onSurface,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '${(progress * 100).toInt()}%',
                                style: TextStyle(
                                  color: courseColor,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                              valueColor: AlwaysStoppedAnimation<Color>(courseColor),
                              minHeight: 10,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),

            
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.only(bottom: 32),
                itemCount: modules.length,
                itemBuilder: (context, index) {
                  final module = modules[index];
                  final isExpanded = _expandedModules.contains(module.id);
                  final progressProvider = Provider.of<ProgressProvider>(context);
                  
                  // Calculate module completion
                  int completedLessons = 0;
                  for (var l in module.lessons) {
                    if (progressProvider.isLessonCompleted(l.id) || progressProvider.isLessonCompleted(l.title)) {
                      completedLessons++;
                    }
                  }
                  final bool isModuleCompleted = completedLessons == module.lessons.length && module.lessons.isNotEmpty;
                  final lessonCount = module.lessons.length == 1
                      ? '1 lesson'
                      : '${module.lessons.length} lessons';

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isModuleCompleted 
                            ? courseColor.withOpacity(0.3) 
                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                      ),
                    ),
                    child: Column(
                      children: [
                        ListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: isModuleCompleted 
                                  ? courseColor.withOpacity(0.2) 
                                  : Theme.of(context).colorScheme.onSurface.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              isModuleCompleted ? Icons.check_circle : Icons.folder_open,
                              color: isModuleCompleted ? courseColor : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                              size: 24,
                            ),
                          ),
                          title: Text(
                            module.title,
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface,
                              fontFamily: 'JetBrains Mono',
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            '$lessonCount • $completedLessons completed',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                          trailing: Icon(
                            isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.38),
                          ),
                          onTap: () => _openModule(course, index),
                        ),
                        
                        if (isExpanded)
                          Container(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Column(
                              children: module.lessons.asMap().entries.map((entry) {
                                final lessonIndex = entry.key;
                                final lesson = entry.value;
                                final isLocked = _isLessonLocked(course, index, lessonIndex);
                                final isCompleted = progressProvider.isLessonCompleted(lesson.id) || 
                                                  progressProvider.isLessonCompleted(lesson.title);
                                
                                return Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                                  child: ListTile(
                                    dense: true,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    leading: Container(
                                      width: 32,
                                      height: 32,
                                      decoration: BoxDecoration(
                                        color: isLocked 
                                          ? Theme.of(context).colorScheme.onSurface.withOpacity(0.02)
                                          : isCompleted 
                                            ? courseColor.withOpacity(0.15)
                                            : courseColor.withOpacity(0.05),
                                        shape: BoxShape.circle,
                                      ),
                                      child: Icon(
                                        isLocked 
                                          ? Icons.lock_outline 
                                          : isCompleted 
                                            ? Icons.check 
                                            : Icons.play_arrow_rounded,
                                        color: isLocked 
                                          ? Theme.of(context).colorScheme.onSurface.withOpacity(0.12) 
                                          : isCompleted 
                                            ? courseColor 
                                            : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                                        size: 16,
                                      ),
                                    ),
                                    title: Text(
                                      lesson.title,
                                      style: TextStyle(
                                        color: isLocked ? Theme.of(context).colorScheme.onSurface.withOpacity(0.24) : Theme.of(context).colorScheme.onSurface,
                                        fontSize: 13,
                                        fontWeight: isCompleted ? FontWeight.bold : FontWeight.w500,
                                      ),
                                    ),
                                    trailing: isLocked 
                                      ? null 
                                      : Icon(Icons.chevron_right, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.12), size: 16),
                                    onTap: isLocked ? null : () => _openLesson(lesson, index, lessonIndex),
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
}
