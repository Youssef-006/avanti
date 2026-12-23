import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    required this.name,
    required this.profileExists,
    required this.profileLoading,
    required this.profileError,
    required this.totals,
    required this.workoutsLoading,
    this.workoutsErrorMessage,
    required this.onRetryProfile,
    required this.onRetryWorkouts,
  });

  final User user;
  final String name;
  final bool profileExists;
  final bool profileLoading;
  final bool profileError;
  final WorkoutTotals totals;
  final bool workoutsLoading;
  final String? workoutsErrorMessage;
  final VoidCallback onRetryProfile;
  final VoidCallback onRetryWorkouts;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editingName = false;
  bool _loggingOut = false;

  String _initials(String source) {
    final words = source.trim().split(RegExp(r'\s+'));
    if (words.first.isEmpty) return '?';
    final first = String.fromCharCode(words.first.runes.first);
    if (words.length == 1) return first.toUpperCase();
    final last = String.fromCharCode(words.last.runes.first);
    return (first + last).toUpperCase();
  }

  Future<void> _editName() async {
    if (_editingName || _loggingOut) return;
    setState(() => _editingName = true);
    try {
      final name = await showDialog<String>(
        context: context,
        builder: (_) => _EditNameDialog(name: widget.name),
      );
      if (!mounted || name == null || name == widget.name) return;

      final firestore = FirestoreService();
      if (widget.profileExists) {
        await firestore.updateName(widget.user.uid, name);
      } else {
        // This also recovers if the app was closed during registration.
        await firestore.createProfile(
          widget.user.uid,
          name,
          widget.user.email!,
        );
      }
      if (mounted) showMessage(context, 'Name updated.');
    } on FirebaseException {
      if (mounted) {
        showMessage(context, 'Could not update your name. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _editingName = false);
    }
  }

  Future<void> _logout() async {
    if (_loggingOut || _editingName) return;
    setState(() => _loggingOut = true);
    try {
      final confirmed = await confirmAction(
        context,
        title: 'Log out of Avanti?',
        message: 'You can sign back in with your email and password.',
        action: 'Log out',
      );
      if (!mounted || !confirmed) return;
      await AuthService().signOut();
    } on FirebaseAuthException catch (error) {
      if (mounted) showMessage(context, AuthService.errorMessage(error));
    } finally {
      if (mounted) setState(() => _loggingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final email = widget.user.email ?? '';
    final name = widget.name.isEmpty ? 'Your profile' : widget.name;
    final avatarSource = widget.name.isEmpty ? email : widget.name;
    final workoutsErrorMessage = widget.workoutsErrorMessage;
    final canEdit =
        !widget.profileLoading &&
        !widget.profileError &&
        !_editingName &&
        !_loggingOut;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: CircleAvatar(
            radius: 30,
            backgroundColor: AvantiColors.surface,
            foregroundColor: AvantiColors.orangeText,
            child: Text(
              _initials(avatarSource),
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
            ),
          ),
        ),
        const SizedBox(height: 13),
        Text(name, style: text.headlineMedium),
        const SizedBox(height: 5),
        Text(email, style: text.bodyLarge?.copyWith(color: AvantiColors.muted)),
        const SizedBox(height: 10),
        const Wrap(
          spacing: 7,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Icon(
              Icons.verified_outlined,
              size: 19,
              color: AvantiColors.orangeText,
            ),
            Text(
              'Email verified',
              style: TextStyle(
                color: AvantiColors.orangeText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        if (widget.profileLoading) ...[
          const SizedBox(height: 16),
          const LinearProgressIndicator(),
        ] else if (widget.profileError)
          StatusPanel(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load your profile',
            message: 'Check your connection and try again.',
            actionLabel: 'Retry',
            onAction: widget.onRetryProfile,
          ),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: canEdit ? _editName : null,
          icon: const Icon(Icons.edit_outlined, size: 19),
          label: Text(_editingName ? 'Updating name…' : 'Edit name'),
        ),
        const SizedBox(height: 24),
        Text('All-time activity', style: text.titleLarge),
        const SizedBox(height: 10),
        const Divider(),
        if (widget.workoutsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 14),
            child: LinearProgressIndicator(),
          )
        else if (workoutsErrorMessage != null)
          StatusPanel(
            icon: Icons.cloud_off_outlined,
            title: 'Activity totals unavailable',
            message: workoutsErrorMessage,
            actionLabel: 'Retry',
            onAction: widget.onRetryWorkouts,
          )
        else ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.fitness_center_outlined),
            title: const Text('Workouts recorded'),
            subtitle: Text('${widget.totals.count}', style: text.titleMedium),
          ),
          const Divider(),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.timer_outlined),
            title: const Text('Total duration'),
            subtitle: Text(
              formatDuration(widget.totals.minutes),
              style: text.titleMedium,
            ),
          ),
        ],
        const Divider(),
        const SizedBox(height: 15),
        TextButton.icon(
          onPressed: _editingName || _loggingOut ? null : _logout,
          icon: const Icon(Icons.logout_rounded, size: 20),
          label: Text(_loggingOut ? 'Logging out…' : 'Log out'),
        ),
      ],
    );
  }
}

class _EditNameDialog extends StatefulWidget {
  const _EditNameDialog({required this.name});

  final String name;

  @override
  State<_EditNameDialog> createState() => _EditNameDialogState();
}

class _EditNameDialogState extends State<_EditNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);

  void _save() {
    if (_formKey.currentState!.validate()) {
      Navigator.pop(context, _name.text.trim());
    }
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit name'),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _name,
          decoration: const InputDecoration(labelText: 'Full name'),
          textCapitalization: TextCapitalization.words,
          autofocus: true,
          validator: validateName,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save name')),
      ],
    );
  }
}
