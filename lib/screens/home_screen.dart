import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../widgets/rounded_card.dart';
import '../widgets/xp_level_widget.dart';
import '../providers/course_provider.dart';

import 'learning_paths_screen.dart';
import 'profile_screen.dart';
import '../services/auth_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Load courses when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CourseProvider>(context, listen: false).loadCourses();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Node'),
        actions: [
          IconButton(icon: const Icon(Icons.notifications), onPressed: () {}),
          IconButton(
            icon: const Icon(Icons.person),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => ProfileScreen()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await AuthService().signOut();
              Navigator.popUntil(context, (route) => route.isFirst);
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Welcome back!',
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 8),
            const XPLevelWidget(xp: 1200, level: 5),
            const SizedBox(height: 16),
            Text('Learning Paths',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Expanded(
              child: ListView(
                children: [
                  RoundedCard(
                    title: 'Networking',
                    subtitle: 'Beginner → Master',
                    icon: Icons.wifi,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => LearningPathsScreen()),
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
                            builder: (context) => LearningPathsScreen()),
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
                            builder: (context) => LearningPathsScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
