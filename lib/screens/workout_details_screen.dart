import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/workout_tile.dart';
import 'workout_form_screen.dart';

class WorkoutDetailsScreen extends StatefulWidget {
  const WorkoutDetailsScreen({
    super.key,
    required this.userId,
    required this.workout,
  });

  final String userId;
  final Workout workout;

  @override
  State<WorkoutDetailsScreen> createState() => _WorkoutDetailsScreenState();
}

class _WorkoutDetailsScreenState extends State<WorkoutDetailsScreen> {
  late Workout _workout = widget.workout;
  bool _deleting = false;

  Future<void> _editWorkout() async {
    final edited = await Navigator.push<Workout>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WorkoutFormScreen(userId: widget.userId, workout: _workout),
      ),
    );
    if (!mounted || edited == null) return;
    setState(() => _workout = edited);
    showMessage(context, 'Workout updated.');
  }

  Future<void> _deleteWorkout() async {
    if (_deleting) return;
    setState(() => _deleting = true);

    try {
      final confirmed = await confirmAction(
        context,
        title: 'Delete workout?',
        message: 'This workout will be permanently removed from your activity.',
        action: 'Delete workout',
      );
      if (!mounted || !confirmed) return;
      await FirestoreService().deleteWorkout(_workout.id);
      if (mounted) Navigator.pop(context, true);
    } on FirebaseException {
      if (mounted) {
        showMessage(context, 'Could not delete the workout. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _deleting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context)
        .formatFullDate(_workout.date);
    final distance = _workout.distanceKm;
    return PopScope(
      canPop: !_deleting,
      child: Scaffold(
        appBar: AppBar(title: const Text('Workout details')),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: AvantiColors.surface,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    workoutIcon(_workout.type),
                    size: 26,
                    color: AvantiColors.orangeText,
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(_workout.type, style: text.headlineLarge),
              const SizedBox(height: 5),
              Text(
                date,
                style: text.bodyLarge?.copyWith(color: AvantiColors.muted),
              ),
              const SizedBox(height: 20),
              const Divider(),
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.timer_outlined),
                title: const Text('Duration'),
                subtitle: Text(formatDuration(_workout.durationMinutes)),
              ),
              if (distance != null) ...[
                const Divider(),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.route_outlined),
                  title: const Text('Distance'),
                  subtitle: Text('${formatDistance(distance)} km'),
                ),
              ],
              const Divider(),
              const SizedBox(height: 20),
              Text('Notes', style: text.titleMedium),
              const SizedBox(height: 6),
              Text(
                _workout.notes.isEmpty
                    ? 'No notes for this workout.'
                    : _workout.notes,
                style: text.bodyLarge?.copyWith(
                  color: _workout.notes.isEmpty
                      ? AvantiColors.muted
                      : AvantiColors.ink,
                ),
              ),
              const SizedBox(height: 26),
              OutlinedButton.icon(
                onPressed: _deleting ? null : _editWorkout,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit workout'),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: _deleting ? null : _deleteWorkout,
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.error,
                ),
                icon: const Icon(Icons.delete_outline),
                label: Text(_deleting ? 'Deleting…' : 'Delete workout'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
