import 'package:flutter/material.dart';
import 'package:app_settings/app_settings.dart';
import 'package:provider/provider.dart';
import '../services/notification_service.dart';
import '../core/theme.dart';
import '../providers/settings_provider.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  void _showTimePicker(BuildContext context, SettingsProvider settings) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: settings.reminderTime,
      builder: (context, child) {
        final isLight = Theme.of(context).brightness == Brightness.light;
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: isLight ? Colors.white : Theme.of(context).cardColor,
              hourMinuteTextColor: isLight ? Colors.black87 : Colors.white,
              dialHandColor: kPrimary,
              dialBackgroundColor: isLight ? Colors.grey[200] : kSurface,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != settings.reminderTime) {
      await settings.setReminderTime(picked);
      
      // Schedule the actual daily reminder
      final now = DateTime.now();
      final scheduledDate = DateTime(
        now.year,
        now.month,
        now.day,
        picked.hour,
        picked.minute,
      );
      
      await NotificationService().scheduleReminder(
        id: 999,
        title: 'Daily Coding Goal 🎯',
        body: 'It\'s time for your daily coding session. Let\'s make progress!',
        scheduledDate: scheduledDate.isBefore(now) 
            ? scheduledDate.add(const Duration(days: 1)) 
            : scheduledDate,
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Reminder time set to ${picked.format(context)}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Notifications'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              settings.resetToDefaults();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Settings reset to defaults')),
              );
            },
            child: const Text('Reset', style: TextStyle(color: kPrimary)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(context, 'PUSH NOTIFICATIONS'),
            _buildToggleTile(
              context,
              'Allow Push Notifications',
              'Get instant alerts about your progress',
              settings.pushNotifications,
              (val) async {
                await settings.setPushNotifications(val);
                if (val) {
                  await NotificationService().showNotification(
                    id: 0,
                    title: 'Notifications Enabled! 🚀',
                    body: 'You will now receive updates from Codit.',
                  );
                }
              },
            ),
            AnimatedOpacity(
              opacity: settings.pushNotifications ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: Column(
                children: [
                  _buildToggleTile(
                    context,
                    'Course Updates',
                    'New lessons and course announcements',
                    settings.courseUpdates,
                    settings.pushNotifications
                        ? (val) => settings.setCourseUpdates(val)
                        : (_) {},
                  ),
                  _buildToggleTile(
                    context,
                    'Streak Reminders',
                    'Daily reminders to keep your streak alive',
                    settings.streakReminders,
                    settings.pushNotifications
                        ? (val) => settings.setStreakReminders(val)
                        : (_) {},
                  ),
                  _buildToggleTile(
                    context,
                    'Achievement Unlocked',
                    'Get notified when you earn achievements',
                    settings.achievementNotifications,
                    settings.pushNotifications
                        ? (val) =>
                            settings.setAchievementNotifications(val)
                        : (_) {},
                  ),
                  _buildToggleTile(
                    context,
                    'New Followers',
                    'When someone follows your profile',
                    settings.newFollowers,
                    settings.pushNotifications
                        ? (val) => settings.setNewFollowers(val)
                        : (_) {},
                  ),
                  if (settings.streakReminders && settings.pushNotifications)
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 8),
                      leading: const Icon(Icons.access_time, color: kPrimary),
                      title: Text('Reminder Time',
                          style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
                      trailing: TextButton(
                        onPressed: () => _showTimePicker(context, settings),
                        child: Text(
                          settings.reminderTime.format(context),
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            _buildSectionHeader(context, 'EMAIL NOTIFICATIONS'),
            _buildToggleTile(
              context,
              'Allow Email Notifications',
              'Receive weekly reports and summaries',
              settings.emailNotifications,
              (val) => settings.setEmailNotifications(val),
            ),
            AnimatedOpacity(
              opacity: settings.emailNotifications ? 1.0 : 0.5,
              duration: const Duration(milliseconds: 200),
              child: _buildToggleTile(
                context,
                'Marketing & Offers',
                'Exclusive deals and new course early access',
                settings.marketingEmails,
                settings.emailNotifications
                    ? (val) => settings.setMarketingEmails(val)
                    : (_) {},
              ),
            ),
            const SizedBox(height: 32),
            Divider(color: Theme.of(context).brightness == Brightness.light ? Colors.black12 : Colors.white12, indent: 20, endIndent: 20),
            const SizedBox(height: 24),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'You can manage your global notification settings in your device settings.',
                    style: TextStyle(
                        color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : kGrey.withOpacity(0.6),
                        fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        AppSettings.openAppSettings(type: AppSettingsType.notification);
                      },
                      icon: const Icon(Icons.open_in_new, size: 18),
                      label: const Text('Open Device Settings'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white70,
                        side: BorderSide(color: Theme.of(context).brightness == Brightness.light ? Colors.black26 : Colors.white24),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
            SafeArea(
              child: Container(
                margin: const EdgeInsets.symmetric(horizontal: 20),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).brightness == Brightness.light 
                      ? Colors.grey[100] 
                      : kCard.withOpacity(0.5),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline,
                        color: kGrey.withOpacity(0.7), size: 20),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Notification preferences are synced across all your devices.',
                        style: TextStyle(
                            color: kGrey.withOpacity(0.7), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
      child: Text(
        title,
        style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : kGrey.withOpacity(0.6),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildToggleTile(
      BuildContext context, String title, String subtitle, bool value, ValueChanged<bool> onChanged) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      title: Text(title,
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
              fontWeight: FontWeight.w500, fontSize: 16)),
      subtitle: Text(subtitle,
          style: TextStyle(
              color: Theme.of(context).brightness == Brightness.light ? Colors.black54 : Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              fontSize: 13)),
      trailing: Switch.adaptive(
        value: value,
        onChanged: onChanged,
        activeColor: kPrimary,
      ),
    );
  }
}

