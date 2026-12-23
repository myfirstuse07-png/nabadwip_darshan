import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../shell/app_shell.dart';
import 'auth_service.dart';
import 'login_hero.dart';
import 'login_screen.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key, required this.service});
  final AuthService service;
  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  AuthUser? _user;
  StreamSubscription<AuthUser?>? _sub;
  bool _precached = false;

  @override
  void initState() {
    super.initState();
    _user = widget.service.currentUser;
    _sub = widget.service.userChanges.listen(
      _onUser,
      // Token refresh errors (e.g. offline) keep the stored session.
      onError: (Object e, StackTrace _) => debugPrint('Auth stream: ${e.runtimeType}'),
    );
  }

  void _onUser(AuthUser? user) {
    if (!mounted) return;
    if (user == null && _user != null) {
      // Close dialogs and pushed pages so nothing stays above the login screen.
      Navigator.of(context).popUntil((route) => route.isFirst);
    }
    setState(() => _user = user);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    precacheImage(const AssetImage(LoginHero.asset), context);
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScope(
        service: widget.service,
        user: _user,
        child: _user == null
            ? LoginScreen(service: widget.service)
            // Restores dark status icons after the dark login screen.
            : const AnnotatedRegion<SystemUiOverlayStyle>(
                value: SystemUiOverlayStyle(
                  statusBarColor: Colors.transparent,
                  statusBarIconBrightness: Brightness.dark,
                  statusBarBrightness: Brightness.light,
                ),
                child: AppShell(),
              ),
      );
}
