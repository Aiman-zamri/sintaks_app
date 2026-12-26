import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient? get client {
    try {
      return Supabase.instance.client;
    } catch (_) {
      return null;
    }
  }

  static bool get isInitialized => client != null;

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
      // Demo delay for offline/testing mode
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
              'total_xp': 450,
              'streak_days': 5,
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

  /// Send password reset email via Supabase or fallback demo logic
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
}
