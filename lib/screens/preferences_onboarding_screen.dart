import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../models/user_preferences.dart';
import '../providers/theme_provider.dart';
import 'main_screen.dart';

class PreferencesOnboardingScreen extends StatefulWidget {
  const PreferencesOnboardingScreen({super.key});

  @override
  State<PreferencesOnboardingScreen> createState() =>
      _PreferencesOnboardingScreenState();
}

class _PreferencesOnboardingScreenState
    extends State<PreferencesOnboardingScreen> {
  int _currentStep = 0;
  UserPreferences _preferences = UserPreferences(
    experienceLevel: ExperienceLevel.beginner,
    selectedTopics: [],
    learningGoal: LearningGoal.career,
    themeMode: ThemeMode.light,
  );

  final List<String> _topics = [
    'Flutter',
    'Dart',
    'JavaScript',
    'Python',
    'React',
    'Node.js',
    'UI/UX Design',
    'Firebase',
    'Machine Learning',
    'Data Science',
    'Web Development',
    'Mobile Development',
  ];

  void _nextStep() {
    if (_currentStep < 3) {
      setState(() => _currentStep++);
    } else {
      _finish();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _finish() async {
    // Save preferences and navigate to main screen
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('hasCompletedOnboarding', true);

    if (!mounted) return;
    final themeProvider = context.read<ThemeProvider>();
    themeProvider.setThemeMode(_preferences.themeMode);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // Progress indicator
            Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: List.generate(4, (index) {
                  return Expanded(
                    child: Container(
                      height: 4,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: index <= _currentStep
                            ? primaryColor
                            : isDark
                                ? Colors.white24
                                : Colors.black12,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  );
                }),
              ),
            ),

            // Back button
            if (_currentStep > 0)
              Align(
                alignment: Alignment.centerLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 16),
                  child: IconButton(
                    onPressed: _previousStep,
                    icon: Icon(
                      Icons.arrow_back_ios,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                  ),
                ),
              ),

            // Content
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildStepContent(),
              ),
            ),

            // Next/Finish button
            Padding(
              padding: const EdgeInsets.all(24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  onPressed: _nextStep,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    _currentStep == 3 ? 'Get Started' : 'Continue',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepContent() {
    switch (_currentStep) {
      case 0:
        return _buildThemeStep();
      case 1:
        return _buildExperienceStep();
      case 2:
        return _buildGoalsStep();
      case 3:
        return _buildTopicsStep();
      default:
        return _buildThemeStep();
    }
  }

  Widget _buildThemeStep() {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      key: const ValueKey(0),
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.palette_outlined,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 32),
          Text(
            'Choose Your Style',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Select a theme that suits your vibe. You can change this anytime.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),

          // Theme options
          _buildThemeOption(
            title: 'Light Mode',
            subtitle: 'Clean and bright',
            icon: Icons.wb_sunny,
            isSelected: _preferences.themeMode == ThemeMode.light,
            onTap: () {
              setState(() {
                _preferences =
                    _preferences.copyWith(themeMode: ThemeMode.light);
              });
              // Apply theme immediately for preview
              context.read<ThemeProvider>().setThemeMode(ThemeMode.light);
              // Force rebuild to show new theme
              Future.microtask(() => setState(() {}));
            },
            previewColor: Colors.white,
          ),
          const SizedBox(height: 16),
          _buildThemeOption(
            title: 'Dark Mode',
            subtitle: 'Easy on the eyes',
            icon: Icons.nights_stay,
            isSelected: _preferences.themeMode == ThemeMode.dark,
            onTap: () {
              setState(() {
                _preferences = _preferences.copyWith(themeMode: ThemeMode.dark);
              });
              // Apply theme immediately for preview
              context.read<ThemeProvider>().setThemeMode(ThemeMode.dark);
              // Force rebuild to show new theme
              Future.microtask(() => setState(() {}));
            },
            previewColor: const Color(0xFF0F172A),
          ),
          const SizedBox(height: 16),
          _buildThemeOption(
            title: 'System Default',
            subtitle: 'Follows your device',
            icon: Icons.settings_brightness,
            isSelected: _preferences.themeMode == ThemeMode.system,
            onTap: () {
              setState(() {
                _preferences =
                    _preferences.copyWith(themeMode: ThemeMode.system);
              });
              // Apply theme immediately for preview
              context.read<ThemeProvider>().setThemeMode(ThemeMode.system);
              // Force rebuild to show new theme
              Future.microtask(() => setState(() {}));
            },
            previewColor: isDark ? const Color(0xFF0F172A) : Colors.white,
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required Color previewColor,
  }) {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: previewColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color:
                      isSelected ? primaryColor : Colors.grey.withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Icon(
                icon,
                color: previewColor == Colors.white
                    ? Colors.black87
                    : Colors.white,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildExperienceStep() {
    return Padding(
      key: const ValueKey(1),
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.trending_up,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 32),
          Text(
            'Your Experience Level',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'This helps us recommend the right courses for you.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          _buildExperienceOption(
            title: 'Beginner',
            subtitle: 'Just starting out',
            icon: Icons.school,
            level: ExperienceLevel.beginner,
          ),
          const SizedBox(height: 16),
          _buildExperienceOption(
            title: 'Intermediate',
            subtitle: 'Some coding experience',
            icon: Icons.code,
            level: ExperienceLevel.intermediate,
          ),
          const SizedBox(height: 16),
          _buildExperienceOption(
            title: 'Advanced',
            subtitle: 'Professional developer',
            icon: Icons.workspace_premium,
            level: ExperienceLevel.advanced,
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required ExperienceLevel level,
  }) {
    final isSelected = _preferences.experienceLevel == level;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _preferences = _preferences.copyWith(experienceLevel: level);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 28,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalsStep() {
    return Padding(
      key: const ValueKey(2),
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.emoji_events,
            size: 80,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(height: 32),
          Text(
            'Your Learning Goal',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'What brings you to Codit.?',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 48),
          _buildGoalOption(
            title: 'Career Growth',
            subtitle: 'Advance in my career or switch jobs',
            icon: Icons.work,
            goal: LearningGoal.career,
          ),
          const SizedBox(height: 16),
          _buildGoalOption(
            title: 'Personal Interest',
            subtitle: 'Learn as a hobby',
            icon: Icons.favorite,
            goal: LearningGoal.hobby,
          ),
          const SizedBox(height: 16),
          _buildGoalOption(
            title: 'Skill Building',
            subtitle: 'Master specific technologies',
            icon: Icons.build,
            goal: LearningGoal.skills,
          ),
          const SizedBox(height: 16),
          _buildGoalOption(
            title: 'Build Projects',
            subtitle: 'Create apps and websites',
            icon: Icons.rocket_launch,
            goal: LearningGoal.projects,
          ),
        ],
      ),
    );
  }

  Widget _buildGoalOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required LearningGoal goal,
  }) {
    final isSelected = _preferences.learningGoal == goal;
    final primaryColor = Theme.of(context).colorScheme.primary;

    return GestureDetector(
      onTap: () {
        setState(() {
          _preferences = _preferences.copyWith(learningGoal: goal);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected
              ? primaryColor.withOpacity(0.1)
              : Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.transparent,
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: primaryColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: primaryColor,
                size: 24,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTopicsStep() {
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Padding(
      key: const ValueKey(3),
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.interests,
            size: 80,
            color: primaryColor,
          ),
          const SizedBox(height: 32),
          Text(
            'Topics You\'re Interested In',
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Text(
            'Select all that apply. We\'ll recommend courses based on your interests.',
            style: Theme.of(context).textTheme.bodyMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 12,
                runSpacing: 12,
                children: _topics.map((topic) {
                  final isSelected =
                      _preferences.selectedTopics.contains(topic);
                  return FilterChip(
                    label: Text(topic),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() {
                        final newTopics =
                            List<String>.from(_preferences.selectedTopics);
                        if (selected) {
                          newTopics.add(topic);
                        } else {
                          newTopics.remove(topic);
                        }
                        _preferences =
                            _preferences.copyWith(selectedTopics: newTopics);
                      });
                    },
                    backgroundColor: Theme.of(context).cardColor,
                    selectedColor: primaryColor.withOpacity(0.2),
                    checkmarkColor: primaryColor,
                    labelStyle: TextStyle(
                      color: isSelected ? primaryColor : null,
                      fontWeight:
                          isSelected ? FontWeight.w600 : FontWeight.normal,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? primaryColor
                            : Colors.grey.withOpacity(0.3),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
