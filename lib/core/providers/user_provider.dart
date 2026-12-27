import 'package:flutter/material.dart';
import '../models/user_profile_model.dart';
import '../services/supabase_service.dart';

/// Provider for global user state (Profile, XP, Streak, Level, Sound preferences)
class UserProvider extends ChangeNotifier {
  String _fullName = 'Learner';
  String _email = '';
  String _avatarEmoji = '⚡';
  String? _avatarImagePath;
  int _totalXp = 0;
  int _streakDays = 1;
  int _lessonsCompletedCount = 0;
  int _quizzesWonCount = 0;
  bool _soundEffectsEnabled = true;

  // Getters
  String get fullName => _fullName;
  String get email => _email;
  String get avatarEmoji => _avatarEmoji;
  String? get avatarImagePath => _avatarImagePath;
  int get totalXp => _totalXp;
  int get streakDays => _streakDays;
  int get lessonsCompletedCount => _lessonsCompletedCount;
  int get quizzesWonCount => _quizzesWonCount;
  bool get soundEffectsEnabled => _soundEffectsEnabled;

  int get level => (_totalXp / 150).floor() + 1;
  int get currentLevelXp => _totalXp % 150;
  int get xpForNextLevel => 150;
  double get levelProgress => (currentLevelXp / xpForNextLevel).clamp(0.0, 1.0);

  String get levelTitle {
    if (level < 3) return 'Novice Coder';
    if (level < 6) return 'Java Apprentice';
    if (level < 10) return 'Syntax Specialist';
    return 'Java Master';
  }

  /// Load user profile directly from Supabase DB on login
  Future<void> loadUserProfile(String userId, {String? defaultName, String? defaultEmail}) async {
    final profile = await SupabaseService.getUserProfile(userId);
    if (profile != null) {
      _fullName = profile.fullName.isNotEmpty ? profile.fullName : (defaultName ?? 'Learner');
      _email = profile.email.isNotEmpty ? profile.email : (defaultEmail ?? '');
      _avatarEmoji = profile.avatarEmoji;
      _totalXp = profile.totalXp;
      _lessonsCompletedCount = profile.lessonsCompleted;
      _quizzesWonCount = profile.quizzesWon;
      _soundEffectsEnabled = profile.soundEnabled;

      // Automatic Streak Reset check if user was inactive for > 1 day
      if (profile.updatedAt != null) {
        final daysInactive = DateTime.now().difference(profile.updatedAt!).inDays;
        if (daysInactive > 1) {
          // Missed at least 1 day -> Reset streak to 1 day
          _streakDays = 1;
          _syncToSupabase(userId);
        } else {
          _streakDays = profile.streakDays;
        }
      } else {
        _streakDays = profile.streakDays;
      }

      notifyListeners();
    } else {
      if (defaultName != null && defaultName.isNotEmpty) _fullName = defaultName;
      if (defaultEmail != null && defaultEmail.isNotEmpty) _email = defaultEmail;
      notifyListeners();
      _syncToSupabase(userId);
    }
  }

  void _syncToSupabase(String? userId) {
    final uid = userId ?? SupabaseService.currentUser?.id;
    if (uid != null && SupabaseService.isInitialized) {
      SupabaseService.saveUserProfile(
        UserProfileModel(
          id: uid,
          fullName: _fullName,
          email: _email,
          avatarEmoji: _avatarEmoji,
          totalXp: _totalXp,
          streakDays: _streakDays,
          lessonsCompleted: _lessonsCompletedCount,
          quizzesWon: _quizzesWonCount,
          soundEnabled: _soundEffectsEnabled,
        ),
      );
    }
  }

  void addXp(int points) {
    _totalXp += points;
    _quizzesWonCount++;
    _lessonsCompletedCount++;
    notifyListeners();
    _syncToSupabase(null);
  }

  void completeLesson() {
    _lessonsCompletedCount++;
    notifyListeners();
    _syncToSupabase(null);
  }

  void updateName(String newName) {
    if (newName.trim().isNotEmpty) {
      _fullName = newName.trim();
      notifyListeners();
      _syncToSupabase(null);
    }
  }

  void updateAvatar(String newEmoji) {
    _avatarEmoji = newEmoji;
    _avatarImagePath = null; // Reset image path when selecting preset emoji
    notifyListeners();
    _syncToSupabase(null);
  }

  void updateAvatarImagePath(String? path) {
    _avatarImagePath = path;
    notifyListeners();
    _syncToSupabase(null);
  }

  void setSoundEffects(bool enabled) {
    _soundEffectsEnabled = enabled;
    notifyListeners();
    _syncToSupabase(null);
  }

  void registerNewUser({required String name, required String email}) {
    _fullName = name.isNotEmpty ? name : 'Learner';
    _email = email;
    _avatarEmoji = '⚡';
    _avatarImagePath = null;
    _totalXp = 0;
    _streakDays = 1;
    _lessonsCompletedCount = 0;
    _quizzesWonCount = 0;
    notifyListeners();
    _syncToSupabase(null);
  }

  void login({required String name, required String email}) {
    if (name.isNotEmpty) _fullName = name;
    if (email.isNotEmpty) _email = email;
    notifyListeners();
  }
}
