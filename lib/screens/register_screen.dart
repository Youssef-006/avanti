import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../widgets/app_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirmPassword = TextEditingController();
  late final _auth = AuthService();
  late final _firestore = FirestoreService();

  User? _newUser;
  bool _profileSaved = false;
  bool _submitting = false;
  bool _hidePasswords = true;
  String? _error;

  Future<void> _createAccount() async {
    if (_submitting) return;
    if (_newUser == null && !_formKey.currentState!.validate()) return;
    final name = _name.text.trim();
    final email = _email.text.trim();
    FocusScope.of(context).unfocus();
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      // If Firestore or email fails, retry only the unfinished steps.
      _newUser ??= await _auth.register(email, _password.text);
      final user = _newUser!;
      if (!_profileSaved) {
        await _firestore.createProfile(user.uid, name, user.email ?? email);
        _profileSaved = true;
      }
      await _auth.sendVerification();
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      final message = AuthService.errorMessage(error);
      setState(() {
        _error = _profileSaved
            ? 'Could not send the verification email. $message'
            : message;
      });
    } on FirebaseException {
      if (mounted) {
        setState(() {
          _error = 'Could not save your profile. Check your connection and try again.';
        });
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirmPassword.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final canEdit = !_submitting && _newUser == null;
    return PopScope(
      canPop: !_submitting,
      child: Scaffold(
        body: AuthLayout(
          children: [
            const AvantiWordmark(large: true),
            const SizedBox(height: 30),
            Text('Create account', style: text.headlineLarge),
            const SizedBox(height: 24),
            Form(
              key: _formKey,
              child: AutofillGroup(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _name,
                      enabled: canEdit,
                      decoration: const InputDecoration(labelText: 'Full name'),
                      textCapitalization: TextCapitalization.words,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.name],
                      validator: validateName,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _email,
                      enabled: canEdit,
                      decoration: const InputDecoration(labelText: 'Email'),
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      validator: validateEmail,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _password,
                      enabled: canEdit,
                      decoration: InputDecoration(
                        labelText: 'Password',
                        helperText: 'At least 6 characters',
                        suffixIcon: IconButton(
                          tooltip: _hidePasswords
                              ? 'Show passwords'
                              : 'Hide passwords',
                          onPressed: () =>
                              setState(() => _hidePasswords = !_hidePasswords),
                          icon: Icon(
                            _hidePasswords
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      obscureText: _hidePasswords,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      validator: (value) {
                        if (value == null || value.length < 6) {
                          return 'Use at least 6 characters.';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _confirmPassword,
                      enabled: canEdit,
                      decoration: const InputDecoration(
                        labelText: 'Confirm password',
                      ),
                      obscureText: _hidePasswords,
                      onFieldSubmitted: (_) => _createAccount(),
                      validator: (value) {
                        if (value != _password.text) {
                          return 'The passwords must match.';
                        }
                        return null;
                      },
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 12),
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          _error!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ActionButton(
                      label: _newUser == null
                          ? 'Create account'
                          : 'Finish setup',
                      busy: _submitting,
                      onPressed: _createAccount,
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: _submitting
                          ? null
                          : () => Navigator.pop(context),
                      child: Text(
                        _newUser == null
                            ? 'Back to sign in'
                            : 'Continue to verification',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
