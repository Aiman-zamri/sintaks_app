import 'package:flutter/material.dart';
import '../services/supabase_service.dart';

class ModuleModel {
  final String id;
  final String title;
  final String description;
  final IconData icon;
  final int totalChapters;
  int completedChapters;
  bool isLocked;
  final Color accentColor;

  ModuleModel({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
    required this.totalChapters,
    required this.completedChapters,
    required this.isLocked,
    required this.accentColor,
  });

  double get progress => totalChapters == 0 ? 0 : completedChapters / totalChapters;
}

class ChapterModel {
  final String id;
  final String moduleId;
  final String title;
  final String duration;
  final int xp;
  bool isCompleted;
  bool isCurrent;
  bool isLocked;

  ChapterModel({
    required this.id,
    required this.moduleId,
    required this.title,
    required this.duration,
    required this.xp,
    required this.isCompleted,
    required this.isCurrent,
    required this.isLocked,
  });
}

/// Provider for global Java syllabus roadmap, module unlocks, and chapter progression
class SyllabusProvider extends ChangeNotifier {
  final List<ModuleModel> _modules = [
    ModuleModel(
      id: 'm1',
      title: '1. Java Fundamentals & Logic',
      description: 'Algorithm design, problem solving steps, Variable and constant declarations.',
      icon: Icons.psychology_rounded,
      totalChapters: 2,
      completedChapters: 0,
      isLocked: false,
      accentColor: const Color(0xFF06B6D4),
    ),
    ModuleModel(
      id: 'm2',
      title: '2. Input, Output & Operators',
      description: 'Input and Output Data with Scanner, Operator and Arithmetic Expression evaluation.',
      icon: Icons.terminal_rounded,
      totalChapters: 2,
      completedChapters: 0,
      isLocked: true,
      accentColor: const Color(0xFF8B5CF6),
    ),
    ModuleModel(
      id: 'm3',
      title: '3. Selection & Decision Making',
      description: 'Selection constructs (if, else-if, switch) for conditional execution.',
      icon: Icons.alt_route_rounded,
      totalChapters: 1,
      completedChapters: 0,
      isLocked: true,
      accentColor: const Color(0xFF10B981),
    ),
    ModuleModel(
      id: 'm4',
      title: '4. Repetition, Arrays & Methods',
      description: 'Looping constructs (for, while, do-while), Arrays, and Methods.',
      icon: Icons.loop_rounded,
      totalChapters: 3,
      completedChapters: 0,
      isLocked: true,
      accentColor: const Color(0xFFF59E0B),
    ),
    ModuleModel(
      id: 'm5',
      title: '5. File Input & Output Persistence',
      description: 'File input & Output handling using File, Scanner, and PrintWriter.',
      icon: Icons.folder_open_rounded,
      totalChapters: 1,
      completedChapters: 0,
      isLocked: true,
      accentColor: const Color(0xFF06B6D4),
    ),
  ];

  final List<ChapterModel> _chapters = [
    // Module 1
    ChapterModel(
      id: 'c1',
      moduleId: 'm1',
      title: '1. Algorithm & Problem Solving in Java',
      duration: '10 min',
      xp: 25,
      isCompleted: false,
      isCurrent: true,
      isLocked: false,
    ),
    ChapterModel(
      id: 'c2',
      moduleId: 'm1',
      title: '2. Variable and Constant in Java',
      duration: '12 min',
      xp: 25,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),

    // Module 2
    ChapterModel(
      id: 'c3',
      moduleId: 'm2',
      title: '3. Input and Output Data in Java',
      duration: '15 min',
      xp: 30,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),
    ChapterModel(
      id: 'c4',
      moduleId: 'm2',
      title: '4. Operator and Arithmetic Expression',
      duration: '12 min',
      xp: 30,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),

    // Module 3
    ChapterModel(
      id: 'c5',
      moduleId: 'm3',
      title: '5. Selection Statements in Java',
      duration: '15 min',
      xp: 35,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),

    // Module 4
    ChapterModel(
      id: 'c6',
      moduleId: 'm4',
      title: '6. Looping Constructs in Java',
      duration: '15 min',
      xp: 35,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),
    ChapterModel(
      id: 'c7',
      moduleId: 'm4',
      title: '7. Arrays in Java',
      duration: '15 min',
      xp: 40,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),
    ChapterModel(
      id: 'c8',
      moduleId: 'm4',
      title: '8. Methods in Java',
      duration: '18 min',
      xp: 40,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),

    // Module 5
    ChapterModel(
      id: 'c9',
      moduleId: 'm5',
      title: '9. File Input & Output in Java',
      duration: '20 min',
      xp: 50,
      isCompleted: false,
      isCurrent: false,
      isLocked: true,
    ),
  ];

  List<ModuleModel> get modules => List.unmodifiable(_modules);
  List<ChapterModel> get chapters => List.unmodifiable(_chapters);

  List<ChapterModel> getChaptersForModule(String moduleId) {
    return _chapters.where((c) => c.moduleId == moduleId).toList();
  }

  void resetProgressForNewUser() {
    for (int i = 0; i < _modules.length; i++) {
      _modules[i].completedChapters = 0;
      _modules[i].isLocked = (i != 0);
    }
    for (int i = 0; i < _chapters.length; i++) {
      _chapters[i].isCompleted = false;
      _chapters[i].isCurrent = (i == 0);
      _chapters[i].isLocked = (i != 0);
    }
    notifyListeners();
  }

  /// Fetch & restore user unlocked chapters & module progress from Supabase DB on login
  Future<void> loadUserProgressFromSupabase(String userId) async {
    final progressList = await SupabaseService.getUserProgress(userId);
    resetProgressForNewUser();

    if (progressList.isNotEmpty) {
      for (final p in progressList) {
        if (p.isCompleted) {
          completeChapter(p.chapterId);
        }
      }
    }
  }

  /// Complete a chapter, unlock next chapter, and unlock next module when module is complete
  void completeChapter(String chapterId) {
    final index = _chapters.indexWhere((c) => c.id == chapterId);
    if (index == -1) return;

    final chapter = _chapters[index];
    if (!chapter.isCompleted) {
      chapter.isCompleted = true;
      chapter.isCurrent = false;

      // Increment completed chapters in module
      final moduleIndex = _modules.indexWhere((m) => m.id == chapter.moduleId);
      if (moduleIndex != -1) {
        final module = _modules[moduleIndex];
        module.completedChapters++;

        // If module is finished, unlock next module
        if (module.completedChapters >= module.totalChapters && moduleIndex + 1 < _modules.length) {
          _modules[moduleIndex + 1].isLocked = false;
        }
      }

      // Unlock next chapter in list
      if (index + 1 < _chapters.length) {
        final nextChapter = _chapters[index + 1];
        nextChapter.isLocked = false;
        nextChapter.isCurrent = true;
      }

      notifyListeners();
    }
  }
}
