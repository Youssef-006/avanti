import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({
    super.key,
    required this.user,
    required this.onVerified,
  });

  final User user;
  final VoidCallback onVerified;

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _auth = AuthService();
  String? _pendingAction;

  Future<void> _run(String action, Future<void> Function() callback) async {
    if (_pendingAction != null) return;
    setState(() => _pendingAction = action);
    try {
      await callback();
    } on FirebaseAuthException catch (error) {
      if (mounted) showMessage(context, AuthService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _pendingAction = null);
    }
  }

  Future<void> _checkVerification() async {
    final verified = await _auth.refreshVerification(widget.user.uid);
    if (!mounted) return;
    if (verified) {
      widget.onVerified();
    } else {
      showMessage(context, 'Open the email link, then check again.');
    }
  }

  Future<void> _resend() async {
    await _auth.sendVerification();
    if (mounted) showMessage(context, 'Verification email sent.');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final busy = _pendingAction != null;
    return Scaffold(
      body: AuthLayout(
        children: [
          const AvantiWordmark(large: true),
          const SizedBox(height: 36),
          const Align(
            alignment: Alignment.centerLeft,
            child: Icon(
              Icons.mark_email_unread_outlined,
              size: 36,
              color: AvantiColors.orangeText,
            ),
          ),
          const SizedBox(height: 16),
          Text('Verify your email', style: text.headlineLarge),
          const SizedBox(height: 10),
          Text(
            'Open the verification link sent to the address below. Then return here to check your status.',
            style: text.bodyLarge?.copyWith(color: AvantiColors.muted),
          ),
          const SizedBox(height: 14),
          SelectableText(widget.user.email ?? '', style: text.titleMedium),
          const SizedBox(height: 26),
          ActionButton(
            label: 'Check verification status',
            busy: _pendingAction == 'check',
            onPressed: busy ? null : () => _run('check', _checkVerification),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: busy ? null : () => _run('resend', _resend),
            child: Text(
              _pendingAction == 'resend'
                  ? 'Sending…'
                  : 'Resend verification email',
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: busy ? null : () => _run('logout', _auth.signOut),
            child: const Text('Log out'),
          ),
        ],
      ),
    );
  }
}
