import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({super.key, required this.title, required this.subtitle, required this.icon, this.showBack = false});
  final String title;
  final String subtitle;
  final IconData icon;
  final bool showBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppTheme.background,
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800, color: AppTheme.navy)),
      backgroundColor: AppTheme.background,
    ),
    body: ListView(
      padding: const EdgeInsets.all(22),
      children: [
        Container(
          width: 76, height: 76,
          decoration: BoxDecoration(color: AppTheme.blue.withOpacity(.09), borderRadius: BorderRadius.circular(23)),
          child: Icon(icon, size: 38, color: AppTheme.blue),
        ),
        const SizedBox(height: 22),
        Text(title, style: const TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: AppTheme.ink)),
        const SizedBox(height: 10),
        Text(subtitle, style: const TextStyle(fontSize: 15, height: 1.55, color: AppTheme.muted)),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
          child: const Text('UI placeholder: real data, GPS, maps, routes and planning logic can be added to this module later.', style: TextStyle(color: AppTheme.ink, height: 1.5)),
        ),
      ],
    ),
  );
}
