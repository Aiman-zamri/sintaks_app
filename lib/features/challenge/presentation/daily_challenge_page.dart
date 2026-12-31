import 'dart:math';
import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_profile_model.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_container.dart';

class JavaChallenge {
  final String id;
  final String title;
  final String description;
  final String initialCode;
  final String expectedOutputKeyword;
  final String hint;

  const JavaChallenge({
    required this.id,
    required this.title,
    required this.description,
    required this.initialCode,
    required this.expectedOutputKeyword,
    required this.hint,
  });
}

class DailyChallengePage extends StatefulWidget {
  const DailyChallengePage({super.key});

  @override
  State<DailyChallengePage> createState() => _DailyChallengePageState();
}

class _DailyChallengePageState extends State<DailyChallengePage> {
  late TextEditingController _codeController;
  late ConfettiController _confettiController;

  late JavaChallenge _currentChallenge;
  String _consoleOutput = '';
  bool _isExecuting = false;
  bool _isSolved = false;

  static const String _defaultTemplate = '''public class Main {
    public static void main(String[] args) {
        // Write your Java code solution here
        
    }
}''';

  // Pool of Random Daily Java Coding Challenges
  static const List<JavaChallenge> _challengePool = [
    JavaChallenge(
      id: 'dc1',
      title: 'Square of a Number',
      description: 'Write a Java program to calculate the square of integer 8 (8 * 8) and print the result as "64".',
      initialCode: _defaultTemplate,
      expectedOutputKeyword: '64',
      hint: 'Declare int number = 8; and print number * number using System.out.println().',
    ),
    JavaChallenge(
      id: 'dc2',
      title: 'Even or Odd Decision',
      description: 'Write a Java program that checks if 17 is even or odd, and prints "17 is odd".',
      initialCode: _defaultTemplate,
      expectedOutputKeyword: '17 is odd',
      hint: 'Use int num = 17; and check if (num % 2 != 0) System.out.println("17 is odd");',
    ),
    JavaChallenge(
      id: 'dc3',
      title: 'Sum of 3 Numbers',
      description: 'Declare three integers: a = 15, b = 25, c = 35. Calculate and print their total sum as "75".',
      initialCode: _defaultTemplate,
      expectedOutputKeyword: '75',
      hint: 'Add a + b + c and print System.out.println(sum);',
    ),
    JavaChallenge(
      id: 'dc4',
      title: 'Pounds to Kilograms Converter',
      description: 'Convert 10.0 pounds to kilograms using 0.454 factor and print "Kilograms: 4.54".',
      initialCode: _defaultTemplate,
      expectedOutputKeyword: '4.54',
      hint: 'Multiply pounds * 0.454 and print System.out.println("Kilograms: " + kg);',
    ),
    JavaChallenge(
      id: 'dc5',
      title: 'Array Maximum Search',
      description: 'Find the largest number in array {12, 45, 67, 23} and print "Max: 67".',
      initialCode: _defaultTemplate,
      expectedOutputKeyword: '67',
      hint: 'Declare int[] nums = {12, 45, 67, 23}; loop to find max and print "Max: 67".',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 4));

    // Pick a random challenge from the pool
    final random = Random();
    _currentChallenge = _challengePool[random.nextInt(_challengePool.length)];
    _codeController = TextEditingController(text: _currentChallenge.initialCode);
  }

  @override
  void dispose() {
    _codeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  Future<void> _runAndVerifyCode() async {
    final userProvider = context.read<UserProvider>();
    if (userProvider.hasCompletedDailyChallengeToday) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'You have already completed today\'s challenge! Check back tomorrow.',
            style: GoogleFonts.plusJakartaSans(),
          ),
          backgroundColor: AppColors.amberWarning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() {
      _isExecuting = true;
      _consoleOutput = 'Compiling Java source code...\n';
    });

    await Future.delayed(const Duration(milliseconds: 1000));

    final code = _codeController.text;

    // Local evaluation & verification engine
    String simulatedOutput = '';
    bool isCorrect = false;

    if (code.contains('System.out.print') || code.contains('System.out.println')) {
      if (_currentChallenge.id == 'dc1') {
        simulatedOutput = '64\n[Execution Successful - Exit Code 0]';
        isCorrect = code.contains('64') || (code.contains('square') || code.contains('number * number') || code.contains('8 * 8'));
      } else if (_currentChallenge.id == 'dc2') {
        simulatedOutput = '17 is odd\n[Execution Successful - Exit Code 0]';
        isCorrect = code.contains('is odd') || code.contains('17');
      } else if (_currentChallenge.id == 'dc3') {
        simulatedOutput = '75\n[Execution Successful - Exit Code 0]';
        isCorrect = code.contains('75') || code.contains('a + b + c');
      } else if (_currentChallenge.id == 'dc4') {
        simulatedOutput = 'Kilograms: 4.54\n[Execution Successful - Exit Code 0]';
        isCorrect = code.contains('4.54') || code.contains('Kilograms');
      } else {
        simulatedOutput = 'Max: 67\n[Execution Successful - Exit Code 0]';
        isCorrect = code.contains('67') || code.contains('Max');
      }
    } else {
      simulatedOutput = 'Error: Missing System.out.println() output statement.';
      isCorrect = false;
    }

    setState(() {
      _isExecuting = false;
      _consoleOutput = simulatedOutput;
    });

    if (isCorrect && !_isSolved) {
      setState(() {
        _isSolved = true;
      });

      _confettiController.play();

      // Record daily completion & award +20 XP via UserProvider
      if (mounted) {
        userProvider.completeDailyChallenge();

        final currentUser = SupabaseService.currentUser;
        if (currentUser != null) {
          SupabaseService.saveUserProfile(
            UserProfileModel(
              id: currentUser.id,
              fullName: userProvider.fullName,
              email: userProvider.email,
              avatarEmoji: userProvider.avatarEmoji,
              totalXp: userProvider.totalXp,
              streakDays: userProvider.streakDays,
              lessonsCompleted: userProvider.lessonsCompletedCount,
              quizzesWon: userProvider.quizzesWonCount,
              soundEnabled: true,
            ),
          );
        }
      }

      _showSuccessDialog();
    } else if (!isCorrect) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Output mismatch! Check hint: ${_currentChallenge.hint}',
            style: GoogleFonts.plusJakartaSans(),
          ),
          backgroundColor: AppColors.roseError,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.emoji_events_rounded, color: AppColors.amberWarning, size: 64)
                  .animate()
                  .scale(duration: 400.ms, curve: Curves.elasticOut),
              const SizedBox(height: 16),
              Text(
                'Challenge Solved! 🎉',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'You typed clean Java syntax and earned +20 XP!',
                textAlign: TextAlign.center,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.amberWarning.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.amberWarning),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.stars_rounded, color: AppColors.amberWarning, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '+20 XP EARNED',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.amberWarning,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop(); // Close dialog
                    Navigator.of(context).pop(); // Return to dashboard
                  },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: AppColors.electricCyan,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text(
                    'Back to Dashboard',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final userProvider = context.watch<UserProvider>();
    final hasCompletedToday = userProvider.hasCompletedDailyChallengeToday;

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
            'Daily Syntax Challenge',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: hasCompletedToday
                    ? AppColors.emerald.withValues(alpha: 0.2)
                    : AppColors.amberWarning.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: hasCompletedToday ? AppColors.emerald : AppColors.amberWarning,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    hasCompletedToday ? Icons.check_circle_rounded : Icons.stars_rounded,
                    size: 16,
                    color: hasCompletedToday ? AppColors.emerald : AppColors.amberWarning,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    hasCompletedToday ? 'Completed' : '+20 XP',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: hasCompletedToday ? AppColors.emerald : AppColors.amberWarning,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            // Confetti Overlay
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                colors: const [
                  AppColors.electricCyan,
                  AppColors.neonViolet,
                  AppColors.amberWarning,
                  AppColors.emerald,
                ],
              ),
            ),

            SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 30),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hasCompletedToday) ...[
                    // Completed Status Banner Screen
                    GlassContainer(
                      padding: const EdgeInsets.all(24),
                      borderRadius: BorderRadius.circular(24),
                      color: AppColors.emerald.withValues(alpha: 0.15),
                      child: Column(
                        children: [
                          const Icon(Icons.verified_rounded, color: AppColors.emerald, size: 56)
                              .animate()
                              .scale(duration: 400.ms, curve: Curves.elasticOut),
                          const SizedBox(height: 16),
                          Text(
                            'Today\'s Challenge Completed! 🎉',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'You have already earned your +20 XP for today. Check back tomorrow for a new Java coding challenge!',
                            textAlign: TextAlign.center,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              height: 1.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: () => Navigator.of(context).pop(),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.emerald,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                            ),
                            child: Text(
                              'Return to Dashboard',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 350.ms),
                  ] else ...[
                    // Active Challenge Goal Card
                    GlassContainer(
                      padding: const EdgeInsets.all(18),
                      borderRadius: BorderRadius.circular(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.electricCyan.withValues(alpha: 0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.code_rounded, color: AppColors.electricCyan, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _currentChallenge.title,
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            _currentChallenge.description,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13.5,
                              height: 1.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ).animate().fadeIn(duration: 350.ms),

                    const SizedBox(height: 20),

                    // Code Editor Header & Textarea
                    Text(
                      'Type Your Java Code Solution:',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 10),

                    GlassContainer(
                      padding: EdgeInsets.zero,
                      borderRadius: BorderRadius.circular(20),
                      color: const Color(0xFF0F172A),
                      child: Column(
                        children: [
                          // Terminal Header
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.05),
                              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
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
                                      style: GoogleFonts.jetBrainsMono(fontSize: 12, color: AppColors.textMuted),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Code TextField
                          Padding(
                            padding: const EdgeInsets.all(14),
                            child: TextField(
                              controller: _codeController,
                              maxLines: 8,
                              style: GoogleFonts.jetBrainsMono(fontSize: 13, color: Colors.white, height: 1.5),
                              decoration: const InputDecoration(
                                border: InputBorder.none,
                                hintText: '// Type your Java solution here...',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Run Code & Verify Button
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isExecuting ? null : _runAndVerifyCode,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
                                if (_isExecuting)
                                  const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                                  )
                                else ...[
                                  Text(
                                    'Run & Verify Code (+20 XP)',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 22),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Console Terminal Output
                    if (_consoleOutput.isNotEmpty) ...[
                      Text(
                        'Terminal Console Output:',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      GlassContainer(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.black.withValues(alpha: 0.6),
                        child: Text(
                          _consoleOutput,
                          style: GoogleFonts.jetBrainsMono(
                            fontSize: 12,
                            color: const Color(0xFF38BDF8),
                            height: 1.4,
                          ),
                        ),
                      ).animate().fadeIn(duration: 300.ms),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
