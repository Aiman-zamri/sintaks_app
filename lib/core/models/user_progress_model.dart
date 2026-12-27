class UserProgressModel {
  final String? id;
  final String userId;
  final String moduleId;
  final String chapterId;
  final int quizScore;
  final bool isCompleted;
  final DateTime? completedAt;

  const UserProgressModel({
    this.id,
    required this.userId,
    required this.moduleId,
    required this.chapterId,
    required this.quizScore,
    required this.isCompleted,
    this.completedAt,
  });

  factory UserProgressModel.fromJson(Map<String, dynamic> json) {
    return UserProgressModel(
      id: json['id']?.toString(),
      userId: json['user_id'] ?? '',
      moduleId: json['module_id'] ?? '',
      chapterId: json['chapter_id'] ?? '',
      quizScore: json['quiz_score'] ?? 0,
      isCompleted: json['is_completed'] ?? true,
      completedAt: json['completed_at'] != null ? DateTime.tryParse(json['completed_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'module_id': moduleId,
      'chapter_id': chapterId,
      'quiz_score': quizScore,
      'is_completed': isCompleted,
      'completed_at': (completedAt ?? DateTime.now()).toIso8601String(),
    };
  }
}
