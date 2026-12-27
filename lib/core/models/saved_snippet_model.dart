class SavedSnippetModel {
  final String? id;
  final String userId;
  final String title;
  final String language;
  final String code;
  final DateTime? createdAt;

  const SavedSnippetModel({
    this.id,
    required this.userId,
    required this.title,
    required this.language,
    required this.code,
    this.createdAt,
  });

  factory SavedSnippetModel.fromJson(Map<String, dynamic> json) {
    return SavedSnippetModel(
      id: json['id']?.toString(),
      userId: json['user_id'] ?? '',
      title: json['title'] ?? 'Java Snippet',
      language: json['language'] ?? 'Java',
      code: json['code'] ?? '',
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'title': title,
      'language': language,
      'code': code,
      'created_at': (createdAt ?? DateTime.now()).toIso8601String(),
    };
  }
}
