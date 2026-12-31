class UserProfileModel {
  final String id;
  final String fullName;
  final String email;
  final String avatarEmoji;
  final String? avatarUrl;
  final int totalXp;
  final int streakDays;
  final int lessonsCompleted;
  final int quizzesWon;
  final bool soundEnabled;
  final DateTime? updatedAt;

  const UserProfileModel({
    required this.id,
    required this.fullName,
    required this.email,
    required this.avatarEmoji,
    this.avatarUrl,
    required this.totalXp,
    required this.streakDays,
    required this.lessonsCompleted,
    required this.quizzesWon,
    required this.soundEnabled,
    this.updatedAt,
  });

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: json['id'] ?? '',
      fullName: json['full_name'] ?? 'Learner',
      email: json['email'] ?? '',
      avatarEmoji: json['avatar_emoji'] ?? '⚡',
      avatarUrl: json['avatar_url'],
      totalXp: json['total_xp'] ?? 450,
      streakDays: json['streak_days'] ?? 5,
      lessonsCompleted: json['lessons_completed'] ?? 12,
      quizzesWon: json['quizzes_won'] ?? 8,
      soundEnabled: json['sound_enabled'] ?? true,
      updatedAt: json['updated_at'] != null ? DateTime.tryParse(json['updated_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'full_name': fullName,
      'email': email,
      'avatar_emoji': avatarEmoji,
      'avatar_url': avatarUrl,
      'total_xp': totalXp,
      'streak_days': streakDays,
      'lessons_completed': lessonsCompleted,
      'quizzes_won': quizzesWon,
      'sound_enabled': soundEnabled,
      'updated_at': DateTime.now().toIso8601String(),
    };
  }
}
