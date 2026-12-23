import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/config/env.dart';
import 'auth_service.dart';
import 'login_hero.dart';
import 'login_sheet.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.service});
  final AuthService service;
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _busy = false;

  void _snack(String message) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));

  Future<void> _signIn() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.service.signInWithGoogle();
    } on AuthCancelled {
      // Silent by design.
    } on AuthFailure catch (e) {
      if (mounted) _snack(e.message);
    } catch (_) {
      if (mounted) _snack('Sign-in failed. Please try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _open(String url) async {
    if (url.isEmpty) return _snack('Link not configured yet');
    var opened = false;
    try {
      opened = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } catch (_) {}
    if (!opened && mounted) _snack("Couldn't open the link");
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: LoginHero.bottomColor,
          body: Column(
            children: [
              // Painted first, so the sheet covers the wave band.
              const Expanded(child: LoginHero()),
              LoginSheet(
                busy: _busy,
                onGoogle: _signIn,
                onTerms: () => _open(Env.termsUrl),
                onPrivacy: () => _open(Env.privacyUrl),
              ),
            ],
          ),
        ),
      );
}
