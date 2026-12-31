import 'dart:io';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/models/user_profile_model.dart';
import '../../../core/providers/user_provider.dart';
import '../../../core/services/supabase_service.dart';
import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_container.dart';
import '../../auth/presentation/auth_page.dart';

class LeaderboardUser {
  final int rank;
  final String name;
  final int xp;
  final String avatarUrl;
  final bool isCurrentUser;

  const LeaderboardUser({
    required this.rank,
    required this.name,
    required this.xp,
    required this.avatarUrl,
    this.isCurrentUser = false,
  });
}

class ProfilePage extends StatefulWidget {
  final int initialTab;
  final bool hideBackButton;

  const ProfilePage({
    super.key,
    this.initialTab = 0,
    this.hideBackButton = false,
  });

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late int _selectedTab;

  final List<LeaderboardUser> _topLearners = const [
    LeaderboardUser(rank: 1, name: 'DevPro_Sarah', xp: 1420, avatarUrl: '👩‍💻'),
    LeaderboardUser(rank: 2, name: 'Marcus_Dart', xp: 1280, avatarUrl: '👨‍💻'),
    LeaderboardUser(rank: 3, name: 'Elena_Codes', xp: 1150, avatarUrl: '🚀'),
    LeaderboardUser(rank: 4, name: 'Alex Rivera', xp: 450, avatarUrl: '⚡', isCurrentUser: true),
    LeaderboardUser(rank: 5, name: 'Kaelen_Flutter', xp: 420, avatarUrl: '👾'),
    LeaderboardUser(rank: 6, name: 'Zack_Syntax', xp: 390, avatarUrl: '🎯'),
    LeaderboardUser(rank: 7, name: 'Nadia_Dev', xp: 350, avatarUrl: '💡'),
    LeaderboardUser(rank: 8, name: 'Oliver_Code', xp: 310, avatarUrl: '🔥'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedTab = widget.initialTab;
  }

  ImageProvider? _getAvatarImageProvider(String? path) {
    if (path == null || path.isEmpty) return null;
    if (path.startsWith('http://') || path.startsWith('https://')) {
      return NetworkImage(path);
    }
    if (!kIsWeb) {
      try {
        final file = File(path);
        if (file.existsSync()) {
          return FileImage(file);
        }
      } catch (_) {}
    }
    return null;
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final ImagePicker picker = ImagePicker();
      final XFile? image = await picker.pickImage(
        source: source,
        maxWidth: 512,
        maxHeight: 512,
        imageQuality: 85,
      );

      if (image != null && mounted) {
        final userProvider = context.read<UserProvider>();
        final bytes = await image.readAsBytes();
        final fileName = 'avatar_${DateTime.now().millisecondsSinceEpoch}.jpg';

        final bool uploaded = await userProvider.uploadAndSetAvatarImage(
          bytes,
          fileName,
          localPath: image.path,
        );

        if (mounted) {
          Navigator.of(context).pop();

          ScaffoldMessenger.of(context).clearSnackBars();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.transparent,
              elevation: 0,
              content: GlassContainer(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                borderRadius: BorderRadius.circular(16),
                color: AppColors.emerald.withValues(alpha: 0.25),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        uploaded
                            ? 'Profile picture saved!'
                            : 'Profile picture updated!',
                        style: GoogleFonts.plusJakartaSans(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to pick image: $e'),
            backgroundColor: AppColors.roseError,
          ),
        );
      }
    }
  }

  void _showAvatarPickerModal() {
    final avatars = [
      {'emoji': '⚡', 'label': 'Neon Alex'},
      {'emoji': '👨‍💻', 'label': 'Java Coder'},
      {'emoji': '👩‍💻', 'label': 'Dev Sarah'},
      {'emoji': '☕', 'label': 'Java Master'},
      {'emoji': '🚀', 'label': 'Rocket Dev'},
      {'emoji': '👾', 'label': 'Hacker'},
      {'emoji': '🏆', 'label': 'Champion'},
      {'emoji': '🎯', 'label': 'Logic Expert'},
    ];

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: AppColors.background.withValues(alpha: 0.9),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Choose Profile Picture',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Upload a photo from your gallery/storage or select a preset avatar badge.',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 18),

                  // Image Upload Options (Gallery & Camera)
                  Row(
                    children: [
                      Expanded(
                        child: GlassContainer(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.electricCyan.withValues(alpha: 0.15),
                          onTap: () => _pickImage(ImageSource.gallery),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.photo_library_rounded, color: AppColors.electricCyan, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Gallery',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: GlassContainer(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          borderRadius: BorderRadius.circular(16),
                          color: AppColors.neonViolet.withValues(alpha: 0.15),
                          onTap: () => _pickImage(ImageSource.camera),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.camera_alt_rounded, color: AppColors.neonViolet, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Camera',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),
                  Text(
                    'PRESET AVATARS',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                      color: AppColors.textMuted,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 0.9,
                    ),
                    itemCount: avatars.length,
                    itemBuilder: (context, index) {
                      final item = avatars[index];
                      final isSelected = item['emoji'] == context.read<UserProvider>().avatarEmoji;

                      return GestureDetector(
                        onTap: () {
                          context.read<UserProvider>().updateAvatar(item['emoji']!);
                          Navigator.of(context).pop();

                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              behavior: SnackBarBehavior.floating,
                              backgroundColor: Colors.transparent,
                              elevation: 0,
                              content: GlassContainer(
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                borderRadius: BorderRadius.circular(16),
                                color: AppColors.emerald.withValues(alpha: 0.25),
                                child: Row(
                                  children: [
                                    Text(item['emoji']!, style: const TextStyle(fontSize: 20)),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        'Profile avatar updated to "${item['label']}"!',
                                        style: GoogleFonts.plusJakartaSans(
                                          color: Colors.white,
                                          fontSize: 13,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        child: GlassContainer(
                          borderRadius: BorderRadius.circular(16),
                          color: isSelected
                              ? AppColors.electricCyan.withValues(alpha: 0.2)
                              : Colors.white.withValues(alpha: 0.05),
                          borderWidth: isSelected ? 1.5 : 0.8,
                          borderGradient: LinearGradient(
                            colors: isSelected
                                ? [AppColors.electricCyan, AppColors.neonViolet]
                                : [Colors.white10, Colors.white10],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(item['emoji']!, style: const TextStyle(fontSize: 28)),
                              const SizedBox(height: 4),
                              Text(
                                item['label']!,
                                textAlign: TextAlign.center,
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 10,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  color: isSelected ? AppColors.electricCyan : AppColors.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _showEditNameModal(String currentName) {
    final nameController = TextEditingController(text: currentName);

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.background.withValues(alpha: 0.92),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppColors.electricCyan.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.edit_rounded, color: AppColors.electricCyan, size: 22),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Edit Profile Name',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Update your display name across Sintaks and the global Leaderboard.',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: nameController,
                      style: GoogleFonts.plusJakartaSans(color: Colors.white, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        labelStyle: GoogleFonts.plusJakartaSans(color: AppColors.textSecondary),
                        prefixIcon: const Icon(Icons.person_outline_rounded, color: AppColors.electricCyan, size: 20),
                        filled: true,
                        fillColor: Colors.black.withValues(alpha: 0.25),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.12)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: const BorderSide(color: AppColors.electricCyan, width: 1.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      height: 50,
                      child: ElevatedButton(
                        onPressed: () {
                          final newName = nameController.text.trim();
                          if (newName.isNotEmpty) {
                            context.read<UserProvider>().updateName(newName);
                            Navigator.of(context).pop();

                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                behavior: SnackBarBehavior.floating,
                                backgroundColor: Colors.transparent,
                                elevation: 0,
                                content: GlassContainer(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  borderRadius: BorderRadius.circular(16),
                                  color: AppColors.emerald.withValues(alpha: 0.25),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.check_circle_rounded, color: AppColors.emerald, size: 20),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          'Profile name updated to "$newName"!',
                                          style: GoogleFonts.plusJakartaSans(
                                            color: Colors.white,
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.electricCyan,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: Text(
                          'Save Name',
                          style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedMeshBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: widget.hideBackButton
              ? null
              : IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(context).pop(),
                ),
          title: Text(
            'Profile & Leaderboard',
            style: GoogleFonts.plusJakartaSans(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            const SizedBox(height: 10),

            // Frosted Glass Segmented Control
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _buildSegmentedControl(),
            ),

            const SizedBox(height: 20),

            // Tab Content Switcher
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _selectedTab == 0
                    ? _buildProfileTab()
                    : _buildLeaderboardTab(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSegmentedControl() {
    return GlassContainer(
      height: 52,
      borderRadius: BorderRadius.circular(26),
      padding: const EdgeInsets.all(4),
      color: Colors.white.withValues(alpha: 0.06),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final tabWidth = constraints.maxWidth / 2;
          return Stack(
            children: [
              // Sliding Glass Pill Indicator
              AnimatedPositioned(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeOutCubic,
                left: _selectedTab * tabWidth,
                top: 0,
                bottom: 0,
                width: tabWidth,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [AppColors.electricCyan, AppColors.neonViolet],
                    ),
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.electricCyan.withValues(alpha: 0.3),
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
              ),

              // Tab Titles Row
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 0),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          'My Profile',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: _selectedTab == 0 ? FontWeight.bold : FontWeight.w500,
                            color: _selectedTab == 0 ? Colors.white : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedTab = 1),
                      behavior: HitTestBehavior.opaque,
                      child: Center(
                        child: Text(
                          'Leaderboard 🏆',
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 14,
                            fontWeight: _selectedTab == 1 ? FontWeight.bold : FontWeight.w500,
                            color: _selectedTab == 1 ? Colors.white : AppColors.textMuted,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // TAB 1: Profile View
  Widget _buildProfileTab() {
    return Consumer<UserProvider>(
      builder: (context, user, _) {
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
          child: Column(
            children: [
              // Profile Avatar & User Details
              GlassContainer(
                padding: const EdgeInsets.all(22),
                borderRadius: BorderRadius.circular(26),
                child: Column(
                  children: [
                    // Interactive Glowing Avatar Halo with Edit Camera Badge
                    GestureDetector(
                      onTap: _showAvatarPickerModal,
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(3),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.electricCyan, AppColors.neonViolet],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.electricCyan.withValues(alpha: 0.4),
                                  blurRadius: 20,
                                  spreadRadius: 2,
                                ),
                              ],
                            ),
                            child: Builder(
                              builder: (context) {
                                final avatarImage = _getAvatarImageProvider(user.avatarImagePath);
                                return CircleAvatar(
                                  radius: 36,
                                  backgroundColor: const Color(0xFF1E293B),
                                  backgroundImage: avatarImage,
                                  child: avatarImage != null
                                      ? null
                                      : Text(
                                          user.avatarEmoji,
                                          style: const TextStyle(fontSize: 34),
                                        ),
                                );
                              },
                            ),
                          ),

                          // Camera Edit Badge Icon Overlay
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.electricCyan,
                              border: Border.all(color: AppColors.background, width: 2),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.electricCyan.withValues(alpha: 0.5),
                                  blurRadius: 8,
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.camera_alt_rounded,
                              size: 14,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          user.fullName,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () => _showEditNameModal(user.fullName),
                          child: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              color: AppColors.electricCyan.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.electricCyan.withValues(alpha: 0.3),
                              ),
                            ),
                            child: const Icon(
                              Icons.edit_rounded,
                              color: AppColors.electricCyan,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Rank Badge
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.electricCyan.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.electricCyan.withValues(alpha: 0.3)),
                      ),
                      child: Text(
                        'Level ${user.level} • ${user.levelTitle} (${user.totalXp} XP)',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppColors.electricCyan,
                        ),
                      ),
                    ),
                  ],
                ),
              ).animate().fadeIn(duration: 350.ms).slideY(begin: 0.05, end: 0),

              const SizedBox(height: 20),

              // Stats Cards Grid
              Row(
                children: [
                  _buildStatBox(title: 'Lessons', value: '${user.lessonsCompletedCount}', icon: Icons.book_rounded, color: AppColors.electricCyan),
                  const SizedBox(width: 12),
                  _buildStatBox(title: 'Quizzes', value: '${user.quizzesWonCount} Won', icon: Icons.emoji_events_rounded, color: AppColors.emerald),
                  const SizedBox(width: 12),
                  _buildStatBox(title: 'Streak', value: '${user.streakDays} Days', icon: Icons.local_fire_department_rounded, color: AppColors.amberWarning),
                ],
              ).animate().fadeIn(delay: 150.ms, duration: 350.ms),

              const SizedBox(height: 20),

              // Account Options & Logout Card
              GlassContainer(
                padding: const EdgeInsets.all(20),
                borderRadius: BorderRadius.circular(22),
                child: Column(
                  children: [
                    // Logout Button

                // Logout Button
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      await SupabaseService.signOut();
                      if (context.mounted) {
                        context.read<UserProvider>().resetState();
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(builder: (_) => const AuthPage()),
                          (route) => false,
                        );
                      }
                    },
                    icon: const Icon(Icons.logout_rounded, color: AppColors.roseError, size: 20),
                    label: Text(
                      'Log Out of Sintaks',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: AppColors.roseError,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      side: BorderSide(color: AppColors.roseError.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                  ),
                ),
              ],
            ),
          ).animate().fadeIn(delay: 250.ms, duration: 350.ms),
        ],
      ),
    );
      },
    );
  }

  Widget _buildStatBox({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Expanded(
      child: GlassContainer(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        borderRadius: BorderRadius.circular(18),
        child: Column(
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 6),
            Text(
              value,
              style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
            ),
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(fontSize: 11, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  // TAB 2: Leaderboard View with Staggered Podium
  Widget _buildLeaderboardTab() {
    return FutureBuilder<List<UserProfileModel>>(
      future: SupabaseService.getLeaderboard(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(60.0),
            child: Center(
              child: CircularProgressIndicator(color: AppColors.electricCyan),
            ),
          );
        }

        final currentUserId = SupabaseService.currentUser?.id;
        final currentUserProvider = context.watch<UserProvider>();

        List<LeaderboardUser> learners = [];

        if (snapshot.hasData && snapshot.data!.isNotEmpty) {
          final dbProfiles = snapshot.data!;
          for (int i = 0; i < dbProfiles.length; i++) {
            final p = dbProfiles[i];
            final isMe = p.id == currentUserId || p.email == currentUserProvider.email;

            final String avatar = isMe
                ? (currentUserProvider.avatarUrl ?? currentUserProvider.avatarEmoji)
                : (p.avatarUrl ?? p.avatarEmoji);

            learners.add(
              LeaderboardUser(
                rank: i + 1,
                name: isMe ? currentUserProvider.fullName : p.fullName,
                xp: isMe ? currentUserProvider.totalXp : p.totalXp,
                avatarUrl: avatar,
                isCurrentUser: isMe,
              ),
            );
          }
        }

        // Fallback default community learners if DB has < 3 entries
        if (learners.length < 3) {
          final defaults = const [
            LeaderboardUser(rank: 1, name: 'DevPro_Sarah', xp: 1420, avatarUrl: '👩‍💻'),
            LeaderboardUser(rank: 2, name: 'Marcus_Dart', xp: 1280, avatarUrl: '👨‍💻'),
            LeaderboardUser(rank: 3, name: 'Elena_Codes', xp: 1150, avatarUrl: '🚀'),
            LeaderboardUser(rank: 4, name: 'Kaelen_Flutter', xp: 420, avatarUrl: '👾'),
            LeaderboardUser(rank: 5, name: 'Zack_Syntax', xp: 390, avatarUrl: '🎯'),
          ];

          for (final def in defaults) {
            if (!learners.any((l) => l.name == def.name)) {
              learners.add(def);
            }
          }

          learners.sort((a, b) => b.xp.compareTo(a.xp));
          for (int i = 0; i < learners.length; i++) {
            learners[i] = LeaderboardUser(
              rank: i + 1,
              name: learners[i].name,
              xp: learners[i].xp,
              avatarUrl: learners[i].avatarUrl,
              isCurrentUser: learners[i].isCurrentUser,
            );
          }
        }

        final top3 = learners.take(3).toList();
        final rest = learners.skip(3).toList();

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 110),
          child: Column(
            children: [
              // Top 3 Podium
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // Rank 2 (Silver)
                  _buildPodiumTile(user: top3[1], color: const Color(0xFFC0C0C0), height: 110)
                      .animate()
                      .fadeIn(delay: 200.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(width: 12),

                  // Rank 1 (Gold)
                  _buildPodiumTile(user: top3[0], color: const Color(0xFFFFD700), height: 135)
                      .animate()
                      .fadeIn(delay: 100.ms)
                      .slideY(begin: 0.2, end: 0),

                  const SizedBox(width: 12),

                  // Rank 3 (Bronze)
                  _buildPodiumTile(user: top3[2], color: const Color(0xFFCD7F32), height: 95)
                      .animate()
                      .fadeIn(delay: 300.ms)
                      .slideY(begin: 0.2, end: 0),
                ],
              ),

              const SizedBox(height: 28),

              // Ranks 4 to 10 List
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: rest.length,
                itemBuilder: (context, index) {
                  final user = rest[index];
                  final isCurrent = user.isCurrentUser;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    child: GlassContainer(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      borderRadius: BorderRadius.circular(16),
                      color: isCurrent
                          ? AppColors.electricCyan.withValues(alpha: 0.15)
                          : Colors.white.withValues(alpha: 0.05),
                      borderWidth: isCurrent ? 1.5 : 0.8,
                      borderGradient: LinearGradient(
                        colors: isCurrent
                            ? [AppColors.electricCyan, AppColors.neonViolet]
                            : [Colors.white10, Colors.white10],
                      ),
                      child: Row(
                        children: [
                          Text(
                            '#${user.rank}',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: isCurrent ? AppColors.electricCyan : AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(width: 14),
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: const Color(0xFF1E293B),
                            backgroundImage: user.avatarUrl.startsWith('http')
                                ? NetworkImage(user.avatarUrl)
                                : null,
                            child: user.avatarUrl.startsWith('http')
                                ? null
                                : Text(user.avatarUrl, style: const TextStyle(fontSize: 16)),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              user.name,
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
                                color: Colors.white,
                              ),
                            ),
                          ),
                          Text(
                            '${user.xp} XP',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isCurrent ? AppColors.electricCyan : AppColors.amberWarning,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn(delay: (350 + index * 50).ms, duration: 300.ms);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPodiumTile({
    required LeaderboardUser user,
    required Color color,
    required double height,
  }) {
    return Column(
      children: [
        // Avatar Emoji & Rank Pill
        Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            Container(
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: color,
                boxShadow: [
                  BoxShadow(color: color.withValues(alpha: 0.5), blurRadius: 12),
                ],
              ),
              child: CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFF1E293B),
                backgroundImage: user.avatarUrl.startsWith('http')
                    ? NetworkImage(user.avatarUrl)
                    : null,
                child: user.avatarUrl.startsWith('http')
                    ? null
                    : Text(user.avatarUrl, style: const TextStyle(fontSize: 22)),
              ),
            ),
            Positioned(
              top: -12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '#${user.rank}',
                  style: GoogleFonts.plusJakartaSans(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Text(
          user.name,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          '${user.xp} XP',
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            color: color,
            fontWeight: FontWeight.w600,
          ),
        ),

        const SizedBox(height: 8),

        // Glass Podium Pillar
        GlassContainer(
          width: 90,
          height: height,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
          color: color.withValues(alpha: 0.15),
          borderWidth: 1.2,
          borderGradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color, color.withValues(alpha: 0.1)],
          ),
          child: Center(
            child: Icon(Icons.emoji_events_rounded, color: color, size: 28),
          ),
        ),
      ],
    );
  }
}
