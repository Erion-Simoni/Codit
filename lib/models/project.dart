class ProjectStep {
  final String id;
  final String title;
  final String objective;
  final String why;
  final String instruction;
  // Optional "challenge" helpers.
  final String? beforeExample;
  final String? whatChanged;
  final String codeSnippet;
  final String expectedOutput;
  final String hint;
  final List<String> conceptsTaught;
  // Interactive fields (optional; defaults keep legacy JSON working).
  // interactionType: "read" | "type"
  final String interactionType;
  final String? starterCode;
  // validationMode: "normalized_exact" | "required_substrings"
  final String validationMode;
  final List<String> requiredSubstrings;

  ProjectStep({
    required this.id,
    required this.title,
    required this.objective,
    required this.why,
    required this.instruction,
    this.beforeExample,
    this.whatChanged,
    required this.codeSnippet,
    required this.expectedOutput,
    required this.hint,
    required this.conceptsTaught,
    this.interactionType = 'read',
    this.starterCode,
    // Default to a forgiving auto-check, so legacy JSON becomes interactive without
    // requiring us to author validation rules for every step.
    this.validationMode = 'auto',
    this.requiredSubstrings = const [],
  });

  factory ProjectStep.fromJson(Map<String, dynamic> json) {
    return ProjectStep(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      objective: json['objective'] ?? '',
      why: json['why'] ?? '',
      instruction: json['instruction'] ?? '',
      beforeExample: json['beforeExample'],
      whatChanged: json['whatChanged'],
      codeSnippet: json['codeSnippet'] ?? '',
      expectedOutput: json['expectedOutput'] ?? '',
      hint: json['hint'] ?? '',
      conceptsTaught: List<String>.from(json['conceptsTaught'] ?? []),
      interactionType: json['interactionType'] ?? 'read',
      starterCode: json['starterCode'],
      validationMode: json['validationMode'] ?? 'auto',
      requiredSubstrings: List<String>.from(json['requiredSubstrings'] ?? []),
    );
  }
}

class Project {
  final String id;
  final String title;
  final String description;
  final String category;
  final String difficulty;
  final int estimatedMinutes;
  final int xpReward;
  final String prerequisiteCourseId;
  final int prerequisiteModuleIndex;
  final String iconPath;
  final List<ProjectStep> steps;
  final String? completionSummary;
  final List<String>? skillsLearned;
  final String? nextProjectSuggestion;
  final String? completionPreviewAsset;

  Project({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.difficulty,
    required this.estimatedMinutes,
    required this.xpReward,
    required this.prerequisiteCourseId,
    required this.prerequisiteModuleIndex,
    required this.iconPath,
    required this.steps,
    this.completionSummary,
    this.skillsLearned,
    this.nextProjectSuggestion,
    this.completionPreviewAsset,
  });

  factory Project.fromJson(Map<String, dynamic> json) {
    return Project(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      category: json['category'] ?? '',
      difficulty: json['difficulty'] ?? '',
      estimatedMinutes: json['estimatedMinutes'] ?? 0,
      xpReward: json['xpReward'] ?? 0,
      prerequisiteCourseId: json['prerequisiteCourseId'] ?? '',
      prerequisiteModuleIndex: json['prerequisiteModuleIndex'] ?? 0,
      iconPath: json['iconPath'] ?? '',
      steps: (json['steps'] as List<dynamic>? ?? [])
          .map((step) => ProjectStep.fromJson(step))
          .toList(),
      completionSummary: json['completionSummary'],
      skillsLearned: json['skillsLearned'] != null
          ? List<String>.from(json['skillsLearned'])
          : null,
      nextProjectSuggestion: json['nextProjectSuggestion'],
      completionPreviewAsset: json['completionPreviewAsset'],
    );
  }
}
