import 'package:flutter/material.dart';
import '../widgets/rounded_card.dart';

import 'course_viewer_screen.dart';

import 'package:provider/provider.dart';
import '../providers/course_provider.dart';

class LearningPathsScreen extends StatefulWidget {
  const LearningPathsScreen({super.key});

  @override
  _LearningPathsScreenState createState() => _LearningPathsScreenState();
}

class _LearningPathsScreenState extends State<LearningPathsScreen> {
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _loadCourses();
  }

  Future<void> _loadCourses() async {
    setState(() => _loading = true);
    await Provider.of<CourseProvider>(context, listen: false).loadCourses();
    setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Learning Paths')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                RoundedCard(
                  title: 'Networking',
                  subtitle: 'Beginner → Master',
                  icon: Icons.wifi,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseViewerScreen(courseTitle: 'Networking'),
                      ),
                    );
                  },
                ),
                RoundedCard(
                  title: 'Cybersecurity',
                  subtitle: 'Beginner → Master',
                  icon: Icons.security,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseViewerScreen(courseTitle: 'Cybersecurity'),
                      ),
                    );
                  },
                ),
                RoundedCard(
                  title: 'Programming',
                  subtitle: 'Beginner → Master',
                  icon: Icons.code,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            CourseViewerScreen(courseTitle: 'Programming'),
                      ),
                    );
                  },
                ),
              ],
            ),
    );
  }
}
