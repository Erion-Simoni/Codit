import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/theme.dart';
import '../providers/theme_provider.dart';
import '../providers/settings_provider.dart';

class LearningPreferencesScreen extends StatelessWidget {
  const LearningPreferencesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final settings = Provider.of<SettingsProvider>(context);

    String themeValue = 'System';
    if (themeProvider.themeMode == ThemeMode.dark) themeValue = 'Dark Mode';
    if (themeProvider.themeMode == ThemeMode.light) themeValue = 'Light Mode';

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('Learning Preferences'),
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
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          _buildSectionHeader(context, 'DISPLAY'),
          _buildSelectionTile(
            context,
            Icons.dark_mode_outlined,
            'Theme',
            themeValue,
            ['Dark Mode', 'Light Mode', 'System'],
            (val) {
              if (val == 'Dark Mode') {
                themeProvider.setThemeMode(ThemeMode.dark);
              } else if (val == 'Light Mode') {
                themeProvider.setThemeMode(ThemeMode.light);
              } else {
                themeProvider.setThemeMode(ThemeMode.system);
              }
            },
          ),
          _buildSelectionTile(
            context,
            Icons.language_outlined,
            'Language',
            settings.selectedLanguage,
            ['English', 'Spanish', 'French', 'German', 'Chinese', 'Japanese'],
            (val) => settings.setSelectedLanguage(val),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'GOALS'),
          _buildSelectionTile(
            context,
            Icons.timer_outlined,
            'Daily Learning Goal',
            settings.dailyGoal,
            ['15 mins', '30 mins', '1 hour', '2 hours'],
            (val) => settings.setDailyGoal(val),
          ),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.notifications_active_outlined,
                  color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
            title: Text('Goal Reminders',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            trailing: Switch.adaptive(
              value: settings.streakReminders,
              onChanged: (v) => settings.setStreakReminders(v),
              activeColor: kPrimary,
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'CONTENT'),
          SwitchListTile.adaptive(
            title: Text('Auto-play Lessons',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            subtitle: Text('Automatically play next lesson',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 12)),
            value: settings.autoPlayLessons,
            onChanged: (v) => settings.setAutoPlayLessons(v),
            activeColor: kPrimary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.play_circle_outline,
                  color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
          ),
          SwitchListTile.adaptive(
            title: Text('Download over Wi-Fi only',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            subtitle: Text('Save mobile data',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 12)),
            value: settings.wifiOnly,
            onChanged: (v) => settings.setWifiOnly(v),
            activeColor: kPrimary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.wifi, color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
          ),
          SwitchListTile.adaptive(
            title: Text('Subtitles & Captions',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            subtitle: Text('Show text transcriptions',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 12)),
            value: settings.subtitles,
            onChanged: (v) => settings.setSubtitles(v),
            activeColor: kPrimary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.closed_caption,
                  color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
          ),
          SwitchListTile.adaptive(
            title: Text('High Quality Video',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            subtitle: Text('Use more storage for better quality',
                style: TextStyle(
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    fontSize: 12)),
            value: settings.highQuality,
            onChanged: (v) => settings.setHighQuality(v),
            activeColor: kPrimary,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16),
            secondary: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.high_quality,
                  color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
          ),
          const SizedBox(height: 24),
          _buildSectionHeader(context, 'ADVANCED'),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.speed, color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
            title: Text('Playback Speed',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('1.0x',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    size: 18),
              ],
            ),
            onTap: () {
              showModalBottomSheet(
                context: context,
                backgroundColor: Theme.of(context).cardColor,
                shape: const RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.vertical(top: Radius.circular(24))),
                builder: (context) => _buildPlaybackSpeedSheet(context),
              );
            },
          ),
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(10)),
              child: Icon(Icons.code, color: Theme.of(context).brightness == Brightness.light ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
            ),
            title: Text('Code Editor Theme',
                style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white, fontSize: 15)),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Dark',
                    style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold)),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right,
                    color: Theme.of(context)
                        .colorScheme
                        .onSurface
                        .withOpacity(0.6),
                    size: 18),
              ],
            ),
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Code editor theme options coming soon!')),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPlaybackSpeedSheet(BuildContext context) {
    final speeds = ['0.5x', '0.75x', '1.0x', '1.25x', '1.5x', '2.0x'];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Playback Speed',
              style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...speeds.map((speed) => ListTile(
                title: Text(speed, style: TextStyle(color: Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white)),
                trailing: speed == '1.0x'
                    ? const Icon(Icons.check, color: kPrimary)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Playback speed set to $speed')),
                  );
                },
              )),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
      child: Text(
        title,
        style: TextStyle(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.black87
                : kGrey.withOpacity(0.6),
            fontSize: 11,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2),
      ),
    );
  }

  Widget _buildSelectionTile(BuildContext context, IconData icon, String title, String value,
      List<String> options, ValueChanged<String> onSelected) {
    final isLight = Theme.of(context).brightness == Brightness.light;
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: isLight ? Theme.of(context).colorScheme.primary : Colors.white70, size: 20),
      ),
      title: Text(title,
          style: TextStyle(color: isLight ? Colors.black87 : Colors.white, fontSize: 15)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value,
              style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontSize: 14,
                  fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          Icon(Icons.chevron_right,
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
              size: 18),
        ],
      ),
      onTap: () {
        showModalBottomSheet(
          context: context,
          backgroundColor: Theme.of(context).cardColor,
          shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
          builder: (context) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Select $title',
                      style: TextStyle(
                          color: Theme.of(context).brightness == Brightness.light
                              ? Colors.black87
                              : Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...options.map((option) => ListTile(
                        title: Text(option,
                            style: TextStyle(
                                color:
                                    option == value ? kPrimary : (Theme.of(context).brightness == Brightness.light ? Colors.black87 : Colors.white))),
                        trailing: option == value
                            ? const Icon(Icons.check, color: kPrimary)
                            : null,
                        onTap: () {
                          onSelected(option);
                          Navigator.pop(context);
                        },
                      )),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

