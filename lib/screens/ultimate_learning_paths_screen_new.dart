import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/course.dart';
import '../models/lesson.dart';
import '../providers/course_provider.dart';
import '../providers/progress_provider.dart';
import 'lesson_screen.dart';

class UltimateLearningPathsScreen extends StatelessWidget {
  const UltimateLearningPathsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3A5F),
      body: Consumer<CourseProvider>(
        builder: (context, courseProvider, child) {
          if (courseProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (courseProvider.error != null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline, size: 64, color: Colors.red[400]),
                    const SizedBox(height: 16),
                    Text(
                      'Error loading courses',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      courseProvider.error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () => courseProvider.loadCourses(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final courses = courseProvider.courses;
          final allPaths = courses.map((c) => c.path).toSet().toList();
          final allLevels = ['Beginner', 'Advanced', 'Expert'];

          return CustomScrollView(
            slivers: [
              SliverAppBar(
                expandedHeight: 200,
                pinned: true,
                centerTitle: true,
                backgroundColor: const Color(0xFF1E3A5F),
                flexibleSpace: FlexibleSpaceBar(
                  centerTitle: true,
                  titlePadding: const EdgeInsets.only(bottom: 16),
                  title: Text(
                    'All Courses',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'JetBrains Mono',
                    ),
                  ),
                  background: Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF1E3A5F),
                          Color(0xFF162B45),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  color: const Color(0xFF1E3A5F),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Filter by Level:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: true,
                            onSelected: (_) {},
                            selectedColor: Colors.white.withOpacity(0.2),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                          ...allLevels.map((level) => FilterChip(
                            label: Text(level),
                            selected: false,
                            onSelected: (_) {},
                            selectedColor: Colors.white.withOpacity(0.2),
                            labelStyle: const TextStyle(color: Colors.white),
                          )),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Filter by Path:',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          FilterChip(
                            label: const Text('All'),
                            selected: true,
                            onSelected: (_) {},
                            selectedColor: Colors.white.withOpacity(0.2),
                            labelStyle: const TextStyle(color: Colors.white),
                          ),
                          ...allPaths.map((path) => FilterChip(
                            label: Text(path),
                            selected: false,
                            onSelected: (_) {},
                            selectedColor: Colors.white.withOpacity(0.2),
                            labelStyle: const TextStyle(color: Colors.white),
                          )),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final course = courses[index];
                      return _buildCourseCard(context, course);
                    },
                    childCount: courses.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildCourseCard(BuildContext context, Course course) {
    Color courseColor;
    IconData courseIcon;
    String courseEmoji;
    
    switch (course.path.toLowerCase()) {
      case 'python':
        courseColor = const Color(0xFF3776AB);
        courseIcon = Icons.code;
        courseEmoji = '🐍';
        break;
      case 'cybersecurity':
        courseColor = const Color(0xFF00D4AA);
        courseIcon = Icons.security;
        courseEmoji = '🛡️';
        break;
      case 'it':
        courseColor = const Color(0xFF6C63FF);
        courseIcon = Icons.computer;
        courseEmoji = '💻';
        break;
      case 'assembly':
        courseColor = const Color(0xFF8B4513);
        courseIcon = Icons.memory;
        courseEmoji = '⚙️';
        break;
      case 'php':
        courseColor = const Color(0xFF777BB4);
        courseIcon = Icons.web;
        courseEmoji = '🐘';
        break;
      case 'typescript':
        courseColor = const Color(0xFF3178C6);
        courseIcon = Icons.code;
        courseEmoji = '📘';
        break;
      default:
        courseColor = const Color(0xFF1E3A5F);
        courseIcon = Icons.school;
        courseEmoji = '📚';
    }

    final totalLessons = course.modules.fold<int>(0, (sum, m) => sum + m.lessons.length);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          colors: [
            courseColor,
            courseColor.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: courseColor.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => CourseDetailScreen(course: course),
              ),
            );
          },
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        courseIcon,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            course.title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'JetBrains Mono',
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Text(
                                courseEmoji,
                                style: const TextStyle(fontSize: 16),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                course.level,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.9),
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white.withOpacity(0.9),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${course.modules.length} modules • $totalLessons lessons',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.9),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CourseDetailScreen extends StatelessWidget {
  final Course course;

  const CourseDetailScreen({super.key, required this.course});

  @override
  Widget build(BuildContext context) {
    Color courseColor;
    
    switch (course.path.toLowerCase()) {
      case 'python':
        courseColor = const Color(0xFF3776AB);
        break;
      case 'cybersecurity':
        courseColor = const Color(0xFF00D4AA);
        break;
      case 'it':
        courseColor = const Color(0xFF6C63FF);
        break;
      case 'assembly':
        courseColor = const Color(0xFF8B4513);
        break;
      case 'php':
        courseColor = const Color(0xFF777BB4);
        break;
      case 'typescript':
        courseColor = const Color(0xFF3178C6);
        break;
      default:
        courseColor = const Color(0xFF1E3A5F);
    }

    final totalLessons = course.modules.fold<int>(0, (sum, m) => sum + m.lessons.length);

    return Scaffold(
      backgroundColor: const Color(0xFF1E3A5F),
      appBar: AppBar(
        backgroundColor: courseColor,
        title: Text(
          course.title,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'JetBrains Mono',
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            centerTitle: true,
            backgroundColor: courseColor,
            surfaceTintColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 16),
              title: Text(
                course.title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'JetBrains Mono',
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      courseColor,
                      courseColor.withOpacity(0.8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Course Content',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ...course.modules.map((module) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: courseColor.withOpacity(0.3),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.check_circle_outline,
                            color: courseColor,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              module.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
