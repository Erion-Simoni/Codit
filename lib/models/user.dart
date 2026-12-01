class UserModel {
  final String id;
  final String email;
  final String displayName;
  final String? bio; // User's bio/about section
  final int xp;
  final int level;
  final int streak;
  final int projectsSubmitted;
  final double studyTimeTotal; // in hours
  final List<String> achievements;
  final Map<String, double> progress; // courseId: percent
  final bool isGuest;

  UserModel({
    required this.id,
    required this.email,
    required this.displayName,
    this.bio,
    this.xp = 0,
    this.level = 1,
    this.streak = 0,
    this.projectsSubmitted = 0,
    this.studyTimeTotal = 0,
    this.achievements = const [],
    this.progress = const {},
    this.isGuest = false,
  });

  UserModel copyWith({
    String? id,
    String? email,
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
    return UserModel(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      bio: bio ?? this.bio,
      xp: xp ?? this.xp,
      level: level ?? this.level,
      streak: streak ?? this.streak,
      projectsSubmitted: projectsSubmitted ?? this.projectsSubmitted,
      studyTimeTotal: studyTimeTotal ?? this.studyTimeTotal,
      achievements: achievements ?? this.achievements,
      progress: progress ?? this.progress,
      isGuest: isGuest ?? this.isGuest,
    );
  }
}
