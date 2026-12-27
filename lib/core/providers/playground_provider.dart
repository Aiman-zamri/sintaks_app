import 'package:flutter/material.dart';
import '../models/saved_snippet_model.dart';
import '../services/supabase_service.dart';

class SavedCodeSnippet {
  final String id;
  final String title;
  final String language;
  final String date;
  final String code;

  SavedCodeSnippet({
    required this.id,
    required this.title,
    required this.language,
    required this.date,
    required this.code,
  });
}

/// Provider for managing saved code snippets and playground state
class PlaygroundProvider extends ChangeNotifier {
  final List<SavedCodeSnippet> _savedSnippets = [
    SavedCodeSnippet(
      id: 's1',
      title: 'Java Switch Expression & Enums',
      language: 'Java',
      date: '2 hours ago',
      code: '''public static String getStatusMessage(Status status) {
  return switch (status) {
    case INITIAL -> "Ready";
    case LOADING -> "Loading...";
    case SUCCESS -> "Completed!";
    case ERROR   -> "Error occurred";
  };
}''',
    ),
    SavedCodeSnippet(
      id: 's2',
      title: 'Java OOP Class Constructor & Methods',
      language: 'Java',
      date: 'Yesterday',
      code: '''public class Student {
    private String name;
    private int xp;

    public Student(String name, int xp) {
        this.name = name;
        this.xp = xp;
    }

    public void addXp(int points) {
        this.xp += points;
    }
}''',
    ),
    SavedCodeSnippet(
      id: 's3',
      title: 'Java ArrayList & Stream API Filter',
      language: 'Java',
      date: '3 days ago',
      code: '''List<String> names = List.of("Alex", "Sarah", "Marcus");
List<String> filtered = names.stream()
    .filter(name -> name.startsWith("A"))
    .collect(Collectors.toList());''',
    ),
  ];

  List<SavedCodeSnippet> get savedSnippets => List.unmodifiable(_savedSnippets);

  /// Load user snippets from Supabase DB on login
  Future<void> fetchSnippetsFromSupabase() async {
    final user = SupabaseService.currentUser;
    if (user != null && SupabaseService.isInitialized) {
      final dbSnippets = await SupabaseService.getUserSnippets(user.id);
      if (dbSnippets.isNotEmpty) {
        _savedSnippets.clear();
        for (final s in dbSnippets) {
          _savedSnippets.add(
            SavedCodeSnippet(
              id: s.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
              title: s.title,
              language: s.language,
              date: s.createdAt != null ? '${s.createdAt!.day}/${s.createdAt!.month}/${s.createdAt!.year}' : 'Recent',
              code: s.code,
            ),
          );
        }
        notifyListeners();
      }
    }
  }

  /// Save snippet to local state AND push to Supabase DB 'saved_codes' table
  Future<void> addSnippet({required String title, required String code, String language = 'Java'}) async {
    final snippet = SavedCodeSnippet(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      language: language,
      date: 'Just now',
      code: code,
    );

    _savedSnippets.insert(0, snippet);
    notifyListeners();

    // Async insert into Supabase 'saved_codes' table
    final user = SupabaseService.currentUser;
    if (user != null && SupabaseService.isInitialized) {
      await SupabaseService.saveSnippet(
        SavedSnippetModel(
          userId: user.id,
          title: title,
          language: language,
          code: code,
        ),
      );
    }
  }

  /// Delete snippet from local state AND Supabase DB
  Future<void> deleteSnippet(String id) async {
    _savedSnippets.removeWhere((s) => s.id == id);
    notifyListeners();

    if (SupabaseService.isInitialized) {
      await SupabaseService.deleteSnippet(id);
    }
  }
}
