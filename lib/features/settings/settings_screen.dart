import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_service.dart';
import '../auth/login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  Future<void> _run(Future<void> Function() action, {String? done}) async {
    if (_busy) return;
    // Captured first: this screen is removed once the user is signed out.
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      await action();
      if (done != null) messenger.showSnackBar(SnackBar(content: Text(done)));
    } on AuthFailure catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(const SnackBar(content: Text('Something went wrong. Try again.')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _confirmDelete(AuthService service) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete account?'),
        content: const Text('This permanently deletes your account, your profile (name and email) '
            'and your saved and liked places. It cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(
            key: const Key('confirm_delete'),
            style: TextButton.styleFrom(foregroundColor: Colors.red.shade700),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (yes == true && mounted) await _run(service.deleteAccount, done: 'Account deleted');
  }

  @override
  Widget build(BuildContext context) {
    final auth = AuthScope.maybeOf(context);
    final user = auth?.user;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('Settings',
            style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.navy)),
        backgroundColor: AppTheme.background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(22),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                color: AppTheme.blue.withValues(alpha: .09),
                borderRadius: BorderRadius.circular(23),
              ),
              child: const Icon(Icons.settings_outlined, size: 38, color: AppTheme.blue),
            ),
          ),
          const SizedBox(height: 22),
          const Text('Settings',
              style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: AppTheme.ink)),
          const SizedBox(height: 10),
          const Text('Language, accessibility and app preferences will be available here.',
              style: TextStyle(fontSize: 15, height: 1.55, color: AppTheme.muted)),
          const SizedBox(height: 24),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(17, 17, 17, 4),
                  child: Text('Account',
                      style: TextStyle(fontWeight: FontWeight.w800, color: AppTheme.ink)),
                ),
                if (auth != null && user == null)
                  ListTile(
                    leading: const Icon(Icons.login_rounded, color: AppTheme.blue),
                    title: const Text('Sign in with Google', style: TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: const Text('Access your saved places across devices'),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => LoginScreen(service: auth.service),
                        ),
                      );
                    },
                  )
                else if (auth == null)
                  const Padding(
                    padding: EdgeInsets.fromLTRB(17, 4, 17, 17),
                    child: Text('Sign-in is not configured in this build.',
                        style: TextStyle(color: AppTheme.muted)),
                  )
                else ...[
                  ListTile(
                    leading: const Icon(Icons.account_circle_outlined, color: AppTheme.navy),
                    title: Text(user?.name ?? 'Signed in'),
                    subtitle: Text(user?.email ?? ''),
                  ),
                  if (_busy) const LinearProgressIndicator(minHeight: 2),
                  ListTile(
                    enabled: !_busy,
                    leading: const Icon(Icons.logout),
                    title: const Text('Sign out'),
                    onTap: () => _run(auth.service.signOut),
                  ),
                  ListTile(
                    enabled: !_busy,
                    leading: Icon(Icons.delete_outline, color: Colors.red.shade700),
                    title: Text('Delete account', style: TextStyle(color: Colors.red.shade700)),
                    onTap: () => _confirmDelete(auth.service),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
