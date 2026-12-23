import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/auth_gate.dart';
import 'features/auth/auth_service.dart';
import 'features/shell/app_shell.dart';

class NabadwipDarshanApp extends StatelessWidget {
  const NabadwipDarshanApp({super.key, this.authService});

  /// Null (the default) means no sign-in gate.
  final AuthService? authService;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Nabadwip Darshan',
    debugShowCheckedModeBanner: false,
    theme: AppTheme.light,
    home: authService == null ? const AppShell() : AuthGate(service: authService!),
  );
}
