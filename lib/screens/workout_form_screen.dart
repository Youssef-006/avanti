import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/workout_tile.dart';

class WorkoutFormScreen extends StatefulWidget {
  const WorkoutFormScreen({super.key, required this.userId, this.workout});

  final String userId;
  final Workout? workout;

  @override
  State<WorkoutFormScreen> createState() => _WorkoutFormScreenState();
}

class _WorkoutFormScreenState extends State<WorkoutFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scroll = ScrollController();
  late final _duration = TextEditingController(
    text: widget.workout?.durationMinutes.toString() ?? '',
  );
  late final _distance = TextEditingController(
    text: widget.workout?.distanceKm?.toString() ?? '',
  );
  late final _notes = TextEditingController(text: widget.workout?.notes ?? '');
  late String _type = widget.workout?.type ?? Workout.types.first;
  late DateTime _date =
      widget.workout?.date ?? DateUtils.dateOnly(DateTime.now());
  bool _saving = false;

  double? _parseDistance(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Future<void> _selectDate() async {
    FocusScope.of(context).unfocus();
    final today = DateUtils.dateOnly(DateTime.now());
    final firstDate = DateTime(1900);
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: _date.isBefore(firstDate) ? _date : firstDate,
      lastDate: _date.isAfter(today) ? _date : today,
    );
    if (!mounted || selected == null) return;
    setState(() => _date = selected);
  }

  Future<void> _saveWorkout() async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) {
      _scroll.jumpTo(0);
      return;
    }
    setState(() => _saving = true);
    final workout = Workout(
      id: widget.workout?.id ?? '',
      type: _type,
      durationMinutes: int.parse(_duration.text.trim()),
      distanceKm: Workout.supportsDistance(_type)
          ? _parseDistance(_distance.text)
          : null,
      date: _date,
      notes: _notes.text.trim(),
    );

    try {
      final firestore = FirestoreService();
      if (widget.workout == null) {
        await firestore.addWorkout(widget.userId, workout);
      } else {
        await firestore.updateWorkout(workout);
      }
      if (!mounted) return;
      Navigator.pop(context, workout);
    } on FirebaseException catch (error) {
      if (!mounted) return;
      final message = error.code == 'not-found'
          ? 'This workout was deleted. Return to your history.'
          : 'Could not save the workout. Check your connection and try again.';
      showMessage(context, message);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    _duration.dispose();
    _distance.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.workout != null;
    final date = MaterialLocalizations.of(context).formatFullDate(_date);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(title: Text(isEditing ? 'Edit workout' : 'Log workout')),
        body: SafeArea(
          top: false,
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              controller: _scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String>(
                    initialValue: _type,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'Workout type',
                    ),
                    items: [
                      for (final type in Workout.types)
                        DropdownMenuItem(
                          value: type,
                          child: Row(
                            children: [
                              Icon(workoutIcon(type), size: 20),
                              const SizedBox(width: 9),
                              Flexible(child: Text(type)),
                            ],
                          ),
                        ),
                    ],
                    onChanged: _saving
                        ? null
                        : (value) {
                            if (value != null) setState(() => _type = value);
                          },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _duration,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Duration (min)',
                    ),
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final minutes = int.tryParse(value?.trim() ?? '');
                      if (minutes == null || minutes <= 0) {
                        return 'Enter a positive whole number of minutes.';
                      }
                      return null;
                    },
                  ),
                  if (Workout.supportsDistance(_type)) ...[
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _distance,
                      enabled: !_saving,
                      decoration: const InputDecoration(
                        labelText: 'Distance (km, optional)',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.next,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) return null;
                        final distance = _parseDistance(value);
                        if (distance == null ||
                            !distance.isFinite ||
                            distance < 0) {
                          return 'Enter zero or a positive distance.';
                        }
                        return null;
                      },
                    ),
                  ],
                  const SizedBox(height: 14),
                  Material(
                    color: AvantiColors.surface,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: AvantiColors.line),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      enabled: !_saving,
                      leading: const Icon(
                        Icons.calendar_today_outlined,
                        size: 20,
                      ),
                      title: const Text('Workout date'),
                      subtitle: Text(date),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: _selectDate,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _notes,
                    enabled: !_saving,
                    decoration: const InputDecoration(
                      labelText: 'Notes (optional)',
                      alignLabelWithHint: true,
                    ),
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 1000,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: 16),
                  ActionButton(
                    label: isEditing ? 'Save changes' : 'Save workout',
                    busy: _saving,
                    onPressed: _saveWorkout,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
