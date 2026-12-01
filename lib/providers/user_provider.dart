import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';

class UserProvider extends ChangeNotifier {
  UserModel? _user;

  UserModel? get user => _user ?? _mockUser;

  static final _mockUser = UserModel(
    id: 'guest_1',
    email: 'guest@codit.app',
    displayName: 'Guest Learner',
    xp: 0,
    level: 1,
    streak: 0,
    projectsSubmitted: 0,
    studyTimeTotal: 0.0,
    achievements: [],
    progress: {},
    isGuest: true,
  );

  void setUser(UserModel user) {
    _user = user;
    _saveToPrefs();
    notifyListeners();
  }

  void setGuestMode() {
    _user = _mockUser;
    _saveToPrefs();
    notifyListeners();
  }

  void updateUser({
    String? displayName,
    String? bio,
    int? xp,
    int? level,
    int? streak,
    int? projectsSubmitted,
    double? studyTimeTotal,
    List<String>? achievements,
    Map<String, double>? progress,
    bool? isGuest,
  }) {
    final currentUser = _user ?? _mockUser;
    _user = currentUser.copyWith(
      displayName: displayName,
      bio: bio,
      xp: xp,
      level: level,
      streak: streak,
      projectsSubmitted: projectsSubmitted,
      studyTimeTotal: studyTimeTotal,
      achievements: achievements,
      progress: progress,
      isGuest: isGuest,
    );
    _saveToPrefs();
    notifyListeners();
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    if (_user != null) {
      final userMap = {
        'id': _user!.id,
        'email': _user!.email,
        'displayName': _user!.displayName,
        'bio': _user!.bio,
        'xp': _user!.xp,
        'level': _user!.level,
        'streak': _user!.streak,
        'projectsSubmitted': _user!.projectsSubmitted,
        'studyTimeTotal': _user!.studyTimeTotal,
        'achievements': _user!.achievements,
        'progress': _user!.progress,
        'isGuest': _user!.isGuest,
      };
      await prefs.setString('user_data', jsonEncode(userMap));
    }
  }

  Future<void> loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    
    if (userData != null) {
      try {
        final Map<String, dynamic> userMap = jsonDecode(userData);
        _user = UserModel(
          id: userMap['id'],
          email: userMap['email'],
          displayName: userMap['displayName'],
          bio: userMap['bio'],
          xp: userMap['xp'] ?? 0,
          level: userMap['level'] ?? 1,
          streak: userMap['streak'] ?? 0,
          projectsSubmitted: userMap['projectsSubmitted'] ?? 0,
          studyTimeTotal: (userMap['studyTimeTotal'] as num?)?.toDouble() ?? 0.0,
          achievements: List<String>.from(userMap['achievements'] ?? []),
          progress: Map<String, double>.from(
            (userMap['progress'] as Map<String, dynamic>?)?.map(
              (key, value) => MapEntry(key, (value as num).toDouble()),
            ) ?? {},
          ),
          isGuest: userMap['isGuest'] ?? false,
        );
        notifyListeners();
      } catch (e) {
        debugPrint('Failed to load user data: $e');
      }
    }
  }
}
