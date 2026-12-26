import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_highlight/flutter_highlight.dart';
import 'package:flutter_highlight/themes/atom-one-dark.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../quiz/presentation/quiz_page.dart';

class LessonPage extends StatefulWidget {
  final String lessonTitle;
  final String moduleTitle;

  const LessonPage({
    super.key,
    required this.lessonTitle,
    required this.moduleTitle,
  });

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final ScrollController _scrollController = ScrollController();
  double _readingProgress = 0.0;
  final Map<int, bool> _copiedState = {};

  final String _codeSnippet1 = '''
// Java Input/Output & Selection Construct
import java.util.Scanner;

public class Main {
    public static void main(String[] args) {
        // Output Data
        System.out.println("=== Java Grade Selection System ===");
        
        int score = 88; // Exam Score
        
        // Selection Construct (If-Else)
        if (score >= 90) {
            System.out.println("Grade: A (Outstanding Performance!) 🎉");
        } else if (score >= 80) {
            System.out.println("Grade: B (Great Job in Java!) 🚀");
        } else {
            System.out.println("Grade: C (Keep Practicing!) 💪");
        }
    }
}''';

  final String _codeSnippet2 = '''
// Java Switch Selection Construct
public class Main {
    public static void main(String[] args) {
        String role = "STUDENT";
        
        String accessLevel = switch (role) {
            case "ADMIN"   -> "Full System Control & Settings";
            case "STUDENT" -> "Access Java Lessons, Quizzes & Playground";
            case "GUEST"   -> "Preview Mode Only";
            default        -> "Unknown Role";
        };

        System.out.println("User Role: " + role);
        System.out.println("Access Level: " + accessLevel);
    }
}''';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateProgress);
  }

  void _updateProgress() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      final progress = (_scrollController.offset / _scrollController.position.maxScrollExtent)
          .clamp(0.0, 1.0);
      setState(() {
        _readingProgress = progress;
      });
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_updateProgress);
    _scrollController.dispose();
    super.dispose();
  }

  void _copyToClipboard(int codeIndex, String code) {
    Clipboard.setData(ClipboardData(text: code));
    setState(() {
      _copiedState[codeIndex] = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() {
          _copiedState[codeIndex] = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            widget.lessonTitle,
            style: GoogleFonts.plusJakartaSans(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          actions: [
            IconButton(
              icon: const Icon(Icons.bookmark_border_rounded, color: Colors.white),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Lesson bookmarked to your saved collection!',
                      style: GoogleFonts.plusJakartaSans(),
                    ),
                    behavior: SnackBarBehavior.floating,
                    backgroundColor: AppColors.electricCyan.withValues(alpha: 0.9),
                  ),
                );
              },
            ),
          ],
          bottom: PreferredSize(
            preferredSize: const Size.fromHeight(4),
            child: LinearProgressIndicator(
              value: _readingProgress,
              minHeight: 3,
              backgroundColor: Colors.white.withValues(alpha: 0.1),
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.electricCyan),
            ),
          ),
        ),
        body: Stack(
          children: [
            // Scrollable Reading Content
            SingleChildScrollView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Topic Tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.electricCyan.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      widget.moduleTitle.toUpperCase(),
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                        color: AppColors.electricCyan,
                      ),
                    ),
                  ).animate().fadeIn(duration: 300.ms),

                  const SizedBox(height: 12),

                  // Lesson Title Heading
                  Text(
                    widget.lessonTitle,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                    ),
                  ).animate().fadeIn(delay: 100.ms),

                  const SizedBox(height: 16),

                  // Section 1: Intro Card
                  GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: BorderRadius.circular(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.lightbulb_outline_rounded, color: AppColors.amberWarning, size: 22),
                            const SizedBox(width: 8),
                            Text(
                              'Key Concept',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Modern Java (Java 14+) introduced Switch Expressions with the arrow operator "->". Unlike traditional switch statements, switch expressions evaluate to a value, prevent implicit fall-through, and do not require "break" keywords.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 200.ms).slideY(begin: 0.05, end: 0),

                  const SizedBox(height: 24),

                  // Section 2: Code Snippet 1
                  _buildCodeBlockSection(
                    title: '1. Switch Expression Syntax',
                    code: _codeSnippet1,
                    codeIndex: 1,
                  ).animate().fadeIn(delay: 300.ms).slideY(begin: 0.05, end: 0),

                  const SizedBox(height: 24),

                  // Section 3: Explanation Note
                  GlassContainer(
                    padding: const EdgeInsets.all(18),
                    borderRadius: BorderRadius.circular(20),
                    color: AppColors.neonViolet.withValues(alpha: 0.08),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Arrow Syntax & Multiple Case Labels',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You can combine multiple matching cases separated by commas (e.g. case "mon", "tue" ->) to streamline multi-condition branching in Java.',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 13.5,
                            height: 1.5,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ).animate().fadeIn(delay: 400.ms),

                  const SizedBox(height: 24),

                  // Section 4: Code Snippet 2
                  _buildCodeBlockSection(
                    title: '2. Multiple Case Labels with Arrow Syntax',
                    code: _codeSnippet2,
                    codeIndex: 2,
                  ).animate().fadeIn(delay: 500.ms).slideY(begin: 0.05, end: 0),

                  const SizedBox(height: 30),
                ],
              ),
            ),

            // Slide-up Reveal CTA Bar at the Bottom
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: GlassContainer(
                blur: 24,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                color: AppColors.background.withValues(alpha: 0.8),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => QuizPage(
                            moduleTitle: widget.moduleTitle,
                            lessonTitle: widget.lessonTitle,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      padding: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                      backgroundColor: Colors.transparent,
                    ),
                    child: Ink(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AppColors.electricCyan, AppColors.neonViolet],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.electricCyan.withValues(alpha: 0.35),
                            blurRadius: 16,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        alignment: Alignment.center,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Take Quiz Challenge',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 20),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ).animate().slideY(begin: 0.5, end: 0, duration: 400.ms, curve: Curves.easeOutCubic),
          ],
        ),
      ),
    );
  }

  Widget _buildCodeBlockSection({
    required String title,
    required String code,
    required int codeIndex,
  }) {
    final isCopied = _copiedState[codeIndex] ?? false;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 10),
        GlassContainer(
          borderRadius: BorderRadius.circular(18),
          color: const Color(0xFF0F172A),
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              // Code Block Header
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.05),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFF5F56))),
                        const SizedBox(width: 6),
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFFFFBD2E))),
                        const SizedBox(width: 6),
                        Container(width: 10, height: 10, decoration: const BoxDecoration(shape: BoxShape.circle, color: Color(0xFF27C93F))),
                        const SizedBox(width: 12),
                        Text(
                          'Main.java',
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),

                    // Copy Code Button with Morphing Animation
                    GestureDetector(
                      onTap: () => _copyToClipboard(codeIndex, code),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: isCopied
                              ? AppColors.emerald.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isCopied
                                ? AppColors.emerald
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Icon(
                                isCopied ? Icons.check_rounded : Icons.copy_rounded,
                                key: ValueKey<bool>(isCopied),
                                size: 14,
                                color: isCopied ? AppColors.emerald : Colors.white,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              isCopied ? 'Copied!' : 'Copy',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: isCopied ? AppColors.emerald : Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Syntax Highlighted View
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(14),
                child: HighlightView(
                  code,
                  language: 'java',
                  theme: atomOneDarkTheme,
                  textStyle: GoogleFonts.jetBrainsMono(
                    fontSize: 12.5,
                    height: 1.5,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
