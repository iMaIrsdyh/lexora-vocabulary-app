import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/app_settings_provider.dart';
import '../services/auth_service.dart';
import '../utils/app_decorations.dart';
import '../widgets/app_widgets.dart';
import 'explore/explore_page.dart';
import 'home/home_page.dart';
import 'settings/settings_page.dart';
import 'vocabulary/my_vocabulary_page.dart';
import 'welcome/welcome_page.dart';

class MainShell extends StatefulWidget {
  final AuthService authService;

  const MainShell({super.key, required this.authService});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;
  String? _selectedCategory;

  void _openCategory(String category) {
    setState(() {
      _selectedCategory = category;
      _index = 1;
    });
  }

  Future<void> _completeWelcome() async {
    try {
      await context.read<AppSettingsProvider>().completeWelcome();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not save your welcome preference. Please retry.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<AppSettingsProvider>();
    if (settings.isLoading) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const BrandMark(size: 54),
                const SizedBox(height: 16),
                Text(
                  'LEXORA',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.8,
                  ),
                ),
                const SizedBox(height: 20),
                const SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator.adaptive(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation(Color(0xFFF27A69)),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!settings.welcomeCompleted) {
      return Scaffold(body: WelcomePage(onGetStarted: _completeWelcome));
    }

    final pages = [
      HomePage(
        onCategorySelected: _openCategory,
        onProfileTap: () => setState(() => _index = 3),
        onExplore: () => setState(() => _index = 1),
        onVocabularyTap: () => setState(() => _index = 2),
      ),
      ExplorePage(initialCategory: _selectedCategory),
      MyVocabularyPage(onExplore: () => setState(() => _index = 1)),
      SettingsPage(
        authService: widget.authService,
        onVocabularyTap: () => setState(() => _index = 2),
      ),
    ];
    final isExpanded = MediaQuery.sizeOf(context).width >= 700;

    return Scaffold(
      body: Row(
        children: [
          if (isExpanded) _buildNavigationRail(context),
          Expanded(
            child: IndexedStack(index: _index, children: pages),
          ),
        ],
      ),
      bottomNavigationBar: isExpanded ? null : _buildNavigationBar(context),
    );
  }

  Widget _buildNavigationBar(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 6, 14, 10),
        child: Container(
          decoration: AppDecorations.navigation(context),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: NavigationBar(
              selectedIndex: _index,
              onDestinationSelected: (value) => setState(() => _index = value),
              backgroundColor: Colors.transparent,
              indicatorColor:
                  (isDark ? const Color(0xFFF27A69) : const Color(0xFFB9342D))
                      .withValues(alpha: 0.15),
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.travel_explore_outlined),
                  selectedIcon: Icon(Icons.travel_explore_rounded),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.bookmark_border_rounded),
                  selectedIcon: Icon(Icons.bookmark_rounded),
                  label: 'My Vocabulary',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationRail(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 8, 12),
        child: Container(
          width: 88,
          decoration: AppDecorations.glass(context, radius: 24),
          child: NavigationRail(
            selectedIndex: _index,
            onDestinationSelected: (value) => setState(() => _index = value),
            labelType: NavigationRailLabelType.all,
            groupAlignment: -0.5,
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: Text('Home'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.travel_explore_outlined),
                selectedIcon: Icon(Icons.travel_explore_rounded),
                label: Text('Explore'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.bookmark_border_rounded),
                selectedIcon: Icon(Icons.bookmark_rounded),
                label: Text('My Vocabulary'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: Text('Profile'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
