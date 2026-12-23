import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import 'screens/login_screen.dart';
import 'screens/main_screen.dart';
import 'screens/register_screen.dart';
import 'screens/verify_email_screen.dart';
import 'widgets/app_widgets.dart';

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final _session = FirebaseAuth.instance.authStateChanges();
  bool _registrationOpen = false;
  User? _verifiedUser;

  Future<void> _openRegistration() async {
    if (_registrationOpen) return;
    setState(() => _registrationOpen = true);
    // Firebase signs in during registration. Keep this route alive until
    // the profile and verification email steps are finished.
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
    if (!mounted) return;
    setState(() => _registrationOpen = false);
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: _session,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Scaffold(
            body: AuthLayout(
              children: [
                StatusPanel(
                  icon: Icons.cloud_off_outlined,
                  title: 'Could not restore your session',
                  message: 'Close Avanti and reopen it to try again.',
                ),
              ],
            ),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final sessionUser = snapshot.data;
        if (sessionUser == null || _registrationOpen) {
          _verifiedUser = null;
          return LoginScreen(onRegister: _openRegistration);
        }
        final refreshedUser = _verifiedUser;
        final user =
            refreshedUser != null && refreshedUser.uid == sessionUser.uid
            ? refreshedUser
            : sessionUser;
        if (user.emailVerified) {
          return MainScreen(key: ValueKey(user.uid), user: user);
        }

        return VerifyEmailScreen(
          key: ValueKey(user.uid),
          user: user,
          onVerified: () {
            setState(() => _verifiedUser = FirebaseAuth.instance.currentUser);
          },
        );
      },
    );
  }
}
