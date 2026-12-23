import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/press_feedback.dart';
import '../home/home_screen.dart';
import '../common/feature_screen.dart';
import '../map/map_screen.dart';
import '../settings/settings_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});
  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int selected = 0;
  final pages = const [
    HomeScreen(),
    FeatureScreen(title: 'Explore', subtitle: 'Discover temples, ghats and visitor attractions across Nabadwip and Mayapur.', icon: Icons.explore_outlined),
    MapScreen(),
    FeatureScreen(title: 'Saved Places', subtitle: 'Your bookmarked temples, ghats and places will appear here.', icon: Icons.favorite_border),
    SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // One top-level Scaffold only. This keeps the body and bottom navigation
    // in the same layout coordinate system and prevents nested-Scaffold issues.
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(index: selected, children: pages),
      ),
      bottomNavigationBar: Material(
        color: Colors.white,
        elevation: 12,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                _navItem(Icons.home_rounded, 'Home', 0),
                _navItem(Icons.explore_outlined, 'Explore', 1),
                _navItem(Icons.location_on_outlined, 'Map', 2),
                _navItem(Icons.favorite_border_rounded, 'Saved', 3),
                _navItem(Icons.settings_outlined, 'Settings', 4),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _navItem(IconData icon, String label, int index) {
    final active = selected == index;
    return Expanded(
      child: PressFeedback(
        radius: 12,
        child: InkWell(
        onTap: () => setState(() => selected = index),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: active ? AppTheme.blue : AppTheme.navy),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: active ? FontWeight.w800 : FontWeight.w600, color: active ? AppTheme.blue : AppTheme.navy)),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              width: active ? 35 : 0,
              height: 3,
              decoration: BoxDecoration(color: AppTheme.blue, borderRadius: BorderRadius.circular(5)),
            ),
          ],
        ),
      )),
    );
  }
}
