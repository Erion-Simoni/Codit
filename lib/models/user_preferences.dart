import 'package:flutter/material.dart';

enum ExperienceLevel {
  beginner,
  intermediate,
  advanced,
}

enum LearningGoal {
  career,
  hobby,
  skills,
  projects,
}

class UserPreferences {
  final ThemeMode themeMode;
  final ExperienceLevel experienceLevel;
  final LearningGoal learningGoal;
  final List<String> selectedTopics;
  final int dailyGoalMinutes;
  final bool notificationsEnabled;

  UserPreferences({
    this.themeMode = ThemeMode.system,
    this.experienceLevel = ExperienceLevel.beginner,
    this.learningGoal = LearningGoal.career,
    this.selectedTopics = const [],
    this.dailyGoalMinutes = 30,
    this.notificationsEnabled = true,
  });

  UserPreferences copyWith({
    ThemeMode? themeMode,
    ExperienceLevel? experienceLevel,
    LearningGoal? learningGoal,
    List<String>? selectedTopics,
    int? dailyGoalMinutes,
    bool? notificationsEnabled,
  }) {
    return UserPreferences(
      themeMode: themeMode ?? this.themeMode,
      experienceLevel: experienceLevel ?? this.experienceLevel,
      learningGoal: learningGoal ?? this.learningGoal,
      selectedTopics: selectedTopics ?? this.selectedTopics,
      dailyGoalMinutes: dailyGoalMinutes ?? this.dailyGoalMinutes,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'themeMode': themeMode.index,
      'experienceLevel': experienceLevel.index,
      'learningGoal': learningGoal.index,
      'selectedTopics': selectedTopics,
      'dailyGoalMinutes': dailyGoalMinutes,
      'notificationsEnabled': notificationsEnabled,
    };
  }

  factory UserPreferences.fromMap(Map<String, dynamic> map) {
    return UserPreferences(
      themeMode: ThemeMode.values[map['themeMode'] ?? 0],
      experienceLevel: ExperienceLevel.values[map['experienceLevel'] ?? 0],
      learningGoal: LearningGoal.values[map['learningGoal'] ?? 0],
      selectedTopics: List<String>.from(map['selectedTopics'] ?? []),
      dailyGoalMinutes: map['dailyGoalMinutes'] ?? 30,
      notificationsEnabled: map['notificationsEnabled'] ?? true,
    );
  }
}
