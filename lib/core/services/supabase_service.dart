import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/saved_snippet_model.dart';
import '../models/user_profile_model.dart';
import '../models/user_progress_model.dart';

class SupabaseService {
  static SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static bool get isInitialized => client != null;

  static User? get currentUser => client?.auth.currentUser;

  /// Sign out current user session
  static Future<void> signOut() async {
    if (isInitialized) {
      try {
        await client!.auth.signOut();
      } catch (_) {}
    }
  }

  /// Authenticate user via Supabase or fallback demo logic
  static Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    if (isInitialized) {
      try {
        final response = await client!.auth.signInWithPassword(
          email: email,
          password: password,
        );
        return response.user != null;
      } on AuthException catch (e) {
        final msg = e.message.toLowerCase();
        if (msg.contains('email not confirmed')) {
          throw Exception('Email not confirmed! Turn off "Confirm email" in Supabase Dashboard > Authentication > Providers > Email for instant login.');
        } else if (msg.contains('invalid login credentials')) {
          throw Exception('Invalid email or password. Please check your credentials or switch to the Register tab.');
        }
        throw Exception(e.message);
      } catch (e) {
        throw Exception(e.toString().replaceAll('Exception: ', ''));
      }
    } else {
      await Future.delayed(const Duration(seconds: 1));
      if (email.contains('@') && password.length >= 6) {
        return true;
      }
      throw Exception('Invalid credentials. Password must be at least 6 characters.');
    }
  }

  /// Register user via Supabase or fallback demo logic
  static Future<bool> signUp({
    required String email,
    required String password,
    required String name,
  }) async {
    if (isInitialized) {
      try {
        final response = await client!.auth.signUp(
          email: email,
          password: password,
          data: {'full_name': name},
        );

        if (response.user != null) {
          // Sync profile to public.profiles table
          try {
            await client!.from('profiles').upsert({
              'id': response.user!.id,
              'full_name': name,
              'email': email,
              'avatar_emoji': '⚡',
              'avatar_url': null,
              'total_xp': 0,
              'streak_days': 1,
              'lessons_completed': 0,
              'quizzes_won': 0,
              'sound_enabled': true,
            });
          } catch (_) {
            // RLS or table missing fallback
          }
          return true;
        }
        return false;
      } on AuthException catch (e) {
        final msg = e.message.toLowerCase();
        if (msg.contains('email not confirmed')) {
          throw Exception('Account created! Turn off "Confirm email" in Supabase Dashboard > Authentication > Providers > Email for instant login.');
        } else if (msg.contains('already registered')) {
          throw Exception('This email is already registered. Please switch to the Login tab.');
        }
        throw Exception(e.message);
      } catch (e) {
        throw Exception(e.toString().replaceAll('Exception: ', ''));
      }
    } else {
      await Future.delayed(const Duration(seconds: 1));
      if (email.contains('@') && password.length >= 6) {
        return true;
      }
      throw Exception('Registration failed. Please enter a valid email and password.');
    }
  }

  /// Send password reset email
  static Future<bool> resetPassword(String email) async {
    if (isInitialized) {
      try {
        await client!.auth.resetPasswordForEmail(
          email,
          redirectTo: 'https://vqsmdybkyzblgxfzodee.supabase.co/auth/v1/verify',
        );
        return true;
      } on AuthException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception(e.toString().replaceAll('Exception: ', ''));
      }
    } else {
      await Future.delayed(const Duration(seconds: 1));
      if (email.contains('@')) return true;
      throw Exception('Please enter a valid registered email address.');
    }
  }

  /// Update password for recovery session
  static Future<bool> updatePassword(String newPassword) async {
    if (isInitialized) {
      try {
        await client!.auth.updateUser(
          UserAttributes(password: newPassword),
        );
        return true;
      } on AuthException catch (e) {
        throw Exception(e.message);
      } catch (e) {
        throw Exception(e.toString().replaceAll('Exception: ', ''));
      }
    } else {
      await Future.delayed(const Duration(seconds: 1));
      if (newPassword.length >= 6) return true;
      throw Exception('Password must be at least 6 characters long.');
    }
  }

  /// Fetch user profile from Supabase
  static Future<UserProfileModel?> getUserProfile(String userId) async {
    if (!isInitialized) return null;
    try {
      final res = await client!.from('profiles').select().eq('id', userId).single();
      return UserProfileModel.fromJson(res);
    } catch (_) {
      return null;
    }
  }

  /// Save / Update User Profile stats
  static Future<bool> saveUserProfile(UserProfileModel profile) async {
    if (!isInitialized) return false;
    try {
      await client!.from('profiles').upsert(profile.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Upload profile avatar image to Supabase Storage bucket ('avatars')
  static Future<String?> uploadAvatar({
    required String userId,
    required Uint8List bytes,
    required String fileName,
  }) async {
    if (!isInitialized) return null;
    try {
      final path = '$userId/$fileName';
      await client!.storage.from('avatars').uploadBinary(
            path,
            bytes,
            fileOptions: const FileOptions(
              upsert: true,
              contentType: 'image/jpeg',
            ),
          );

      final publicUrl = client!.storage.from('avatars').getPublicUrl(path);
      return publicUrl;
    } catch (_) {
      return null;
    }
  }

  /// Record user progress for completed chapter
  static Future<bool> saveProgress(UserProgressModel progress) async {
    if (!isInitialized) return false;
    try {
      await client!.from('user_progress').insert(progress.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetch user progress (completed chapters)
  static Future<List<UserProgressModel>> getUserProgress(String userId) async {
    if (!isInitialized) return [];
    try {
      final List res = await client!.from('user_progress').select().eq('user_id', userId);
      return res.map((item) => UserProgressModel.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Save Java code snippet
  static Future<bool> saveSnippet(SavedSnippetModel snippet) async {
    if (!isInitialized) return false;
    try {
      await client!.from('saved_codes').insert(snippet.toJson());
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetch user snippets
  static Future<List<SavedSnippetModel>> getUserSnippets(String userId) async {
    if (!isInitialized) return [];
    try {
      final List res = await client!.from('saved_codes').select().eq('user_id', userId).order('created_at', ascending: false);
      return res.map((item) => SavedSnippetModel.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }

  /// Delete snippet by ID
  static Future<bool> deleteSnippet(String snippetId) async {
    if (!isInitialized) return false;
    try {
      await client!.from('saved_codes').delete().eq('id', snippetId);
      return true;
    } catch (_) {
      return false;
    }
  }

  /// Fetch global leaderboard rankings
  static Future<List<UserProfileModel>> getLeaderboard() async {
    if (!isInitialized) return [];
    try {
      final List res = await client!.from('profiles').select().order('total_xp', ascending: false).limit(10);
      return res.map((item) => UserProfileModel.fromJson(item)).toList();
    } catch (_) {
      return [];
    }
  }
}
