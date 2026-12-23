import 'package:flutter/material.dart';
class AppTheme {
  static const navy = Color(0xFF12396D);
  static const blue = Color(0xFF0755A5);
  static const gold = Color(0xFFFFBD2E);
  static const ink = Color(0xFF102F5F);
  static const muted = Color(0xFF707D8D);
  static const background = Color(0xFFF6F8FB);
  static ThemeData get light => ThemeData(
    useMaterial3: true,
    scaffoldBackgroundColor: background,
    colorScheme: ColorScheme.fromSeed(seedColor: blue, primary: blue, secondary: gold),
  );
}
