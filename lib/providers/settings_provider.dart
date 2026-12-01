import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsProvider extends ChangeNotifier {
  // Notification Settings
  bool _pushNotifications = true;
  bool _emailNotifications = false;
  bool _courseUpdates = true;
  bool _streakReminders = true;
  bool _achievementNotifications = true;
  bool _newFollowers = true;
  bool _marketingEmails = false;
  TimeOfDay _reminderTime = const TimeOfDay(hour: 20, minute: 0);

  // Learning Preferences
  String _selectedLanguage = 'English';
  String _dailyGoal = '30 mins';
  bool _autoPlayLessons = true;
  bool _wifiOnly = true;
  bool _subtitles = true;
  bool _highQuality = false;

  // Privacy & Security
  bool _twoFactorEnabled = false;
  bool _privateProfile = false;
  bool _activityStatus = true;

  // Getters
  bool get pushNotifications => _pushNotifications;
  bool get emailNotifications => _emailNotifications;
  bool get courseUpdates => _courseUpdates;
  bool get streakReminders => _streakReminders;
  bool get achievementNotifications => _achievementNotifications;
  bool get newFollowers => _newFollowers;
  bool get marketingEmails => _marketingEmails;
  TimeOfDay get reminderTime => _reminderTime;

  String get selectedLanguage => _selectedLanguage;
  String get dailyGoal => _dailyGoal;
  bool get autoPlayLessons => _autoPlayLessons;
  bool get wifiOnly => _wifiOnly;
  bool get subtitles => _subtitles;
  bool get highQuality => _highQuality;

  bool get twoFactorEnabled => _twoFactorEnabled;
  bool get privateProfile => _privateProfile;
  bool get activityStatus => _activityStatus;

  SettingsProvider() {
    loadSettings();
  }

  Future<void> loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Notifications
    _pushNotifications = prefs.getBool('pushNotifications') ?? true;
    _emailNotifications = prefs.getBool('emailNotifications') ?? false;
    _courseUpdates = prefs.getBool('courseUpdates') ?? true;
    _streakReminders = prefs.getBool('streakReminders') ?? true;
    _achievementNotifications = prefs.getBool('achievementNotifications') ?? true;
    _newFollowers = prefs.getBool('newFollowers') ?? true;
    _marketingEmails = prefs.getBool('marketingEmails') ?? false;
    
    final hour = prefs.getInt('reminderHour') ?? 20;
    final minute = prefs.getInt('reminderMinute') ?? 0;
    _reminderTime = TimeOfDay(hour: hour, minute: minute);

    // Learning
    _selectedLanguage = prefs.getString('selectedLanguage') ?? 'English';
    _dailyGoal = prefs.getString('dailyGoal') ?? '30 mins';
    _autoPlayLessons = prefs.getBool('autoPlayLessons') ?? true;
    _wifiOnly = prefs.getBool('wifiOnly') ?? true;
    _subtitles = prefs.getBool('subtitles') ?? true;
    _highQuality = prefs.getBool('highQuality') ?? false;

    // Privacy
    _twoFactorEnabled = prefs.getBool('twoFactorEnabled') ?? false;
    _privateProfile = prefs.getBool('privateProfile') ?? false;
    _activityStatus = prefs.getBool('activityStatus') ?? true;

    notifyListeners();
  }

  // Setters with persistence
  Future<void> setPushNotifications(bool value) async {
    _pushNotifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pushNotifications', value);
    notifyListeners();
  }

  Future<void> setEmailNotifications(bool value) async {
    _emailNotifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('emailNotifications', value);
    notifyListeners();
  }

  Future<void> setCourseUpdates(bool value) async {
    _courseUpdates = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('courseUpdates', value);
    notifyListeners();
  }

  Future<void> setStreakReminders(bool value) async {
    _streakReminders = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('streakReminders', value);
    notifyListeners();
  }

  Future<void> setAchievementNotifications(bool value) async {
    _achievementNotifications = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('achievementNotifications', value);
    notifyListeners();
  }

  Future<void> setNewFollowers(bool value) async {
    _newFollowers = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('newFollowers', value);
    notifyListeners();
  }

  Future<void> setMarketingEmails(bool value) async {
    _marketingEmails = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('marketingEmails', value);
    notifyListeners();
  }

  Future<void> setReminderTime(TimeOfDay time) async {
    _reminderTime = time;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('reminderHour', time.hour);
    await prefs.setInt('reminderMinute', time.minute);
    notifyListeners();
  }

  Future<void> setSelectedLanguage(String value) async {
    _selectedLanguage = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selectedLanguage', value);
    notifyListeners();
  }

  Future<void> setDailyGoal(String value) async {
    _dailyGoal = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('dailyGoal', value);
    notifyListeners();
  }

  Future<void> setAutoPlayLessons(bool value) async {
    _autoPlayLessons = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('autoPlayLessons', value);
    notifyListeners();
  }

  Future<void> setWifiOnly(bool value) async {
    _wifiOnly = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('wifiOnly', value);
    notifyListeners();
  }

  Future<void> setSubtitles(bool value) async {
    _subtitles = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('subtitles', value);
    notifyListeners();
  }

  Future<void> setHighQuality(bool value) async {
    _highQuality = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('highQuality', value);
    notifyListeners();
  }

  Future<void> setTwoFactorEnabled(bool value) async {
    _twoFactorEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('twoFactorEnabled', value);
    notifyListeners();
  }

  Future<void> setPrivateProfile(bool value) async {
    _privateProfile = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('privateProfile', value);
    notifyListeners();
  }

  Future<void> setActivityStatus(bool value) async {
    _activityStatus = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('activityStatus', value);
    notifyListeners();
  }

  Future<void> resetToDefaults() async {
    _pushNotifications = true;
    _emailNotifications = false;
    _courseUpdates = true;
    _streakReminders = true;
    _achievementNotifications = true;
    _newFollowers = true;
    _marketingEmails = false;
    _reminderTime = const TimeOfDay(hour: 20, minute: 0);
    _selectedLanguage = 'English';
    _dailyGoal = '30 mins';
    _autoPlayLessons = true;
    _wifiOnly = true;
    _subtitles = true;
    _highQuality = false;
    _twoFactorEnabled = false;
    _privateProfile = false;
    _activityStatus = true;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }
}
