import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../providers/course_provider.dart';
import '../providers/progress_provider.dart';
import '../widgets/profile_widgets.dart';
import '../core/theme.dart';
import '../models/user.dart';
import '../models/course.dart';
import '../services/auth_service.dart';
import 'login_screen.dart';
import 'register_screen.dart';

import 'account_settings_screen.dart';
import 'notifications_screen.dart';
import 'privacy_security_screen.dart';
import 'certificates_screen.dart';
import 'learning_preferences_screen.dart';
import 'downloads_screen.dart';
import 'help_center_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final progressProvider = Provider.of<ProgressProvider>(context);
    final courseProvider = Provider.of<CourseProvider>(context);
    final user = userProvider.user;

    if (user == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // --- FUNCTIONAL DATA CALCULATION ---
    int enrolledCount = 0;
    int completedCount = 0;

    // Resolve Skill Progress Dynamically
    final List<MapEntry<String, double>> skillProgress = [];
    for (var course in courseProvider.courses) {
      final progress = progressProvider.getCourseProgress(course);
      if (progress > 0) {
        enrolledCount++;
        skillProgress.add(MapEntry(course.title, progress));
        if (progress >= 1.0) {
          completedCount++;
        }
      }
    }

    // Monthly Stats Calculation
    final now = DateTime.now();
    final firstOfMonth = DateTime(now.year, now.month, 1);
    final monthlyLessons = progressProvider.completionTimestamps.values
        .where((timestamp) => timestamp.isAfter(firstOfMonth))
        .length;

    final xp = user.xp;
    final streak = user.streak;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: RefreshIndicator(
        onRefresh: () async {
          await progressProvider.loadProgress(user.id);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            children: [
              _buildHeader(context, user.displayName, user.email),
              if (user.isGuest) _buildGuestAuthBanner(context),
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // --- STATS GRID ---
                    GridView.count(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisCount: 2,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.2,
                      children: [
                        StatCard(
                          icon: Icons.bookmark_border,
                          label: 'Enrolled',
                          value: enrolledCount.toString(),
                          iconColor: Colors.blueAccent,
                        ),
                        StatCard(
                          icon: Icons.check_circle_outline,
                          label: 'Completed',
                          value: completedCount.toString(),
                          iconColor: Colors.greenAccent,
                        ),
                        StatCard(
                          icon: Icons.star_border,
                          label: 'Points',
                          value: xp.toString(),
                          iconColor: Colors.orangeAccent,
                        ),
                        StatCard(
                          icon: Icons.flash_on,
                          label: 'Streak',
                          value: '$streak days',
                          iconColor: Colors.deepOrangeAccent,
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    _buildSectionTitle(
                        context, 'Skill Progress', Icons.trending_up),
                    const SizedBox(height: 12),
                    skillProgress.isEmpty
                        ? Text('Start learning to see your progress here!',
                            style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.black87
                                    : Colors.white70,
                                fontSize: 13))
                        : Column(
                            children: skillProgress.map<Widget>((entry) {
                              return SkillProgressBar(
                                skill: entry.key,
                                progress: entry.value,
                                color: _getSkillColor(entry.key),
                              );
                            }).toList(),
                          ),

                    const SizedBox(height: 32),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _buildSectionTitle(
                            context, 'Achievements', Icons.workspace_premium),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '${_countEarnedAchievements(user, completedCount)}/5 Earned',
                            style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.black87
                                    : Colors.white70,
                                fontSize: 11,
                                fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          AchievementBadge(
                            title: '7 Day Streak',
                            icon: Icons.local_fire_department,
                            color: Colors.orange,
                            isLocked: streak < 7,
                          ),
                          AchievementBadge(
                            title: 'First Course',
                            icon: Icons.school,
                            color: Colors.blue,
                            isLocked: completedCount < 1,
                          ),
                          AchievementBadge(
                            title: '10 Courses',
                            icon: Icons.library_books,
                            color: Colors.green,
                            isLocked: completedCount < 10,
                          ),
                          AchievementBadge(
                            title: 'Code Master',
                            icon: Icons.laptop,
                            color: Colors.purple,
                            isLocked: xp < 2000,
                          ),
                          AchievementBadge(
                            title: 'Project Pro',
                            icon: Icons.emoji_events,
                            color: Colors.amber,
                            isLocked: user.projectsSubmitted < 5,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),
                    _buildSectionTitle(
                        context, 'This Month', Icons.calendar_today),
                    const SizedBox(height: 16),
                    _buildMonthlyStats(
                      context,
                      lessons: monthlyLessons,
                      studyTime: user.studyTimeTotal,
                      projects: user.projectsSubmitted,
                      certificates: completedCount,
                    ),

                    const SizedBox(height: 32),
                    // ── More Profile Information ──
                    _buildProfileInfoSection(context),
                    
                    const SizedBox(height: 32),
                    // ── Quick Actions ──
                    _buildQuickActionsSection(context),
                    
                    const SizedBox(height: 40),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: () => _handleSignOut(context),
                        icon: Icon(user.isGuest ? Icons.exit_to_app : Icons.logout,
                            color: Colors.redAccent, size: 20),
                        label: Text(user.isGuest ? 'Leave Guest Mode' : 'Sign Out',
                            style: const TextStyle(
                                color: Colors.redAccent,
                                fontWeight: FontWeight.bold)),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          side: BorderSide(
                              color: Colors.redAccent.withOpacity(0.5)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGuestAuthBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: kPrimary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: kPrimary.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          const Text(
            'Save Your Progress! ☁️',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: kPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Sign up now to sync your learning journey across all your devices.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black87
                  : Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: () => _navigateTo(context, const RegisterScreen()),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Sign Up'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: OutlinedButton(
                  onPressed: () => _navigateTo(context, const LoginScreen()),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: kPrimary,
                    side: const BorderSide(color: kPrimary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Sign In'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _navigateTo(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => screen),
    );
  }

  void _handleShare(BuildContext context) {
    final String appLink = 'https://node.app/invite/friend123';

    showModalBottomSheet(
      context: context,
      backgroundColor: Theme.of(context).cardColor,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Share Node',
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.black87
                          : Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        appLink,
                        style: TextStyle(
                            color: Theme.of(context).brightness == Brightness.light
                                ? Colors.black87 // Changed from Colors.black54 to Colors.black87
                                : Colors.white70,
                            fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.pop(context);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Link copied to clipboard!'),
                            backgroundColor: Colors.green,
                          ),
                        );
                      },
                      child: Text('Copy',
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildShareIcon(
                    context,
                    Icons.copy,
                    'Copy Link',
                    () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Link copied to clipboard!'),
                          backgroundColor: Colors.green,
                        ),
                      );
                    },
                  ),
                  _buildShareIcon(
                    context,
                    Icons.message,
                    'SMS',
                    () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening SMS app...')),
                      );
                    },
                  ),
                  _buildShareIcon(
                    context,
                    Icons.email,
                    'Email',
                    () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Opening email app...')),
                      );
                    },
                  ),
                  _buildShareIcon(
                    context,
                    Icons.more_horiz,
                    'More',
                    () {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                            content: Text('Opening share options...')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Text('Invite your friends to start learning!',
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.black87
                          : Colors.white70,
                      fontSize: 14)),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.card_giftcard, color: kPrimary),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Invite & Earn',
                            style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.black87
                                    : Colors.white,
                                fontWeight: FontWeight.bold),
                          ),
                          Text(
                            'Get 1 month free for each friend who joins',
                            style: TextStyle(
                                color: Theme.of(context).brightness == Brightness.light
                                    ? Colors.black87
                                    : Colors.white,
                                fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildShareIcon(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.2)),
            ),
            child: Icon(icon,
                color: Theme.of(context).colorScheme.primary, size: 24),
          ),
          const SizedBox(height: 8),
          Text(label,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 12)),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$feature feature coming soon!'),
        backgroundColor: kPrimary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  Future<void> _handleSignOut(BuildContext context) async {
    final authService = AuthService();
    await authService.signOut();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  Widget _buildHeader(BuildContext context, String name, String email) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final userBio = user?.bio ?? '';
    
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF3B82F6), // Light blue primary
            Color(0xFF60A5FA), // Lighter blue accent
            Color(0xFF93C5FD), // Softest blue
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      child: Stack(
        children: [
          Padding(
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top + 20,
              bottom: 30,
              left: 20,
              right: 20,
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: Colors.white.withOpacity(0.3), width: 2),
                      ),
                      child: CircleAvatar(
                        radius: 45,
                        backgroundColor:
                            Theme.of(context).colorScheme.primary.withOpacity(0.5),
                        child: Text(
                          name.isNotEmpty ? name.substring(0, 1).toUpperCase() : '?',
                          style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Colors.white),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      right: 5,
                      child: Container(
                        height: 20,
                        width: 20,
                        decoration: BoxDecoration(
                          color: Colors.greenAccent,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 3),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  name,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style:
                      TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 14),
                ),
                const SizedBox(height: 12),
                // ── User Bio Section ──
                GestureDetector(
                  onTap: () => _editBio(context),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.3),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.edit, color: Colors.white.withOpacity(0.7), size: 14),
                            const SizedBox(width: 6),
                            Text(
                              'About me',
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          userBio.isNotEmpty ? userBio : 'Tap to add your bio...',
                          style: TextStyle(
                            color: userBio.isNotEmpty
                                ? Colors.white.withOpacity(0.9)
                                : Colors.white.withOpacity(0.6),
                            fontSize: 14,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.yellow.withOpacity(0.9),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.stars, color: Colors.black, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        user!.isGuest ? 'Guest Member' : 'Premium Member',
                        style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 15,
            child: GestureDetector(
              onTap: () => _navigateTo(context, const SettingsScreen()),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.settings_rounded,
                  color: Colors.white.withOpacity(0.9),
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );

  }

  Widget _buildSectionTitle(BuildContext context, String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.primary, size: 20),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  int _countEarnedAchievements(UserModel user, int completedCount) {
    int count = 0;
    if (user.streak >= 7) count++;
    if (completedCount >= 1) count++;
    if (completedCount >= 10) count++;
    if (user.xp >= 2000) count++;
    if (user.projectsSubmitted >= 5) count++;
    return count;
  }

  Widget _buildMonthlyStats(BuildContext context,
      {required int lessons,
      required double studyTime,
      required int projects,
      required int certificates}) {
    final stats = [
      {'label': 'Lessons Completed', 'value': lessons.toString()},
      {'label': 'Study Time', 'value': '${studyTime} hrs'},
      {'label': 'Projects Submitted', 'value': projects.toString()},
      {'label': 'Certificates Earned', 'value': certificates.toString()},
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Theme.of(context).cardColor.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: stats.length,
        separatorBuilder: (context, index) => Divider(
            color: Theme.of(context).dividerColor.withOpacity(0.1), height: 24),
        itemBuilder: (context, index) {
          return Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(stats[index]['label']!,
                  style: TextStyle(
                      color: Theme.of(context).brightness == Brightness.light
                          ? Colors.black87
                          : Colors.white70,
                      fontSize: 14)),
              Text(
                stats[index]['value']!,
                style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurface,
                    fontWeight: FontWeight.bold,
                    fontSize: 14),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildMenuSection(
      BuildContext context, String title, List<Widget> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black87
                  : Colors.white70,
              fontSize: 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2),
        ),
        const SizedBox(height: 8),
        ...items,
      ],
    );
  }

  Color _getSkillColor(String skill) {
    switch (skill.toLowerCase()) {
      case 'python':
        return Colors.blueAccent;
      case 'react':
        return Colors.cyanAccent;
      case 'cybersecurity':
        return Colors.redAccent;
      case 'cloud computing':
        return Colors.purpleAccent;
      default:
        return kPrimary;
    }
  }

  Widget _buildProfileInfoSection(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.person_outline, color: Theme.of(context).colorScheme.primary, size: 20),
              const SizedBox(width: 10),
              Text(
                'Profile Information',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildInfoRow(context, 'Member Since', 'January 2024'),
          _buildInfoRow(context, 'Location', 'San Francisco, CA'),
          _buildInfoRow(context, 'Languages', 'English, Spanish'),
          _buildInfoRow(context, 'Time Zone', 'PST (UTC-8)'),
          _buildInfoRow(context, 'Account Type', 'Premium Member'),
        ],
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light
                  ? Colors.black87
                  : Colors.white70,
              fontSize: 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionsSection(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: Theme.of(context).brightness == Brightness.light
            ? [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.flash_on, color: Theme.of(context).colorScheme.primary, size: 20),
              const SizedBox(width: 10),
              Text(
                'Quick Actions',
                style: TextStyle(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  'Settings',
                  Icons.settings,
                  Colors.blue,
                  () => _navigateTo(context, const AccountSettingsScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  'Help',
                  Icons.help_outline,
                  Colors.green,
                  () => _navigateTo(context, const HelpCenterScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  'Notifications',
                  Icons.notifications_none,
                  Colors.orange,
                  () => _navigateTo(context, const NotificationsScreen()),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildQuickActionCard(
                  context,
                  'Privacy',
                  Icons.lock_outline,
                  Colors.red,
                  () => _navigateTo(context, const PrivacySecurityScreen()),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _editBio(BuildContext context) {
    final userProvider = Provider.of<UserProvider>(context);
    final user = userProvider.user;
    final controller = TextEditingController(text: user?.bio ?? '');
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Edit Bio',
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurface,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: TextField(
          controller: controller,
          maxLines: 4,
          maxLength: 200,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: 'Tell us about yourself...',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              userProvider.updateUser(bio: controller.text.trim());
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Bio updated successfully!'),
                  backgroundColor: Colors.green,
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
            child: const Text(
              'Save',
              style: TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
