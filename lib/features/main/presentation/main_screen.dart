import 'package:flutter/material.dart';

import '../../../core/widgets/animated_mesh_background.dart';
import '../../../core/widgets/glass_bottom_nav.dart';
import '../../dashboard/presentation/dashboard_page.dart';
import '../../playground/presentation/playground_page.dart';
import '../../profile/presentation/profile_page.dart';
import '../../roadmap/presentation/roadmap_page.dart';
import '../../snippets/presentation/snippets_page.dart';

/// Shell container that hosts the persistent floating GlassBottomNav across all 5 main pages
class MainScreen extends StatefulWidget {
  final int initialIndex;

  const MainScreen({
    super.key,
    this.initialIndex = 0,
  });

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  void _onTabChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      DashboardPage(onNavigateTab: _onTabChanged),
      const RoadmapPage(hideBackButton: true),
      const PlaygroundPage(hideBackButton: true),
      const SnippetsPage(hideBackButton: true),
      ProfilePage(initialTab: 0, hideBackButton: true),
    ];

    return AnimatedMeshBackground(
      child: Stack(
        children: [
          // Active Tab Page from IndexedStack
          Positioned.fill(
            child: IndexedStack(
              index: _currentIndex,
              children: pages,
            ),
          ),

          // Persistent Floating Glass Bottom Navigation Bar
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlassBottomNav(
              currentIndex: _currentIndex,
              onTap: _onTabChanged,
            ),
          ),
        ],
      ),
    );
  }
}
