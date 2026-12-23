import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/workout_tile.dart';

class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({
    super.key,
    required this.workouts,
    required this.loading,
    this.errorMessage,
    required this.onRetry,
    required this.onWorkoutTap,
  });

  final List<Workout> workouts;
  final bool loading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final ValueChanged<Workout> onWorkoutTap;

  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  static const _allTypes = 'All types';
  String _type = _allTypes;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final visible = <Workout>[];
    for (final workout in widget.workouts) {
      if (_type == _allTypes || workout.type == _type) visible.add(workout);
    }

    return Padding(
      padding: pagePadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 12),
          Text('Workout history', style: text.headlineMedium),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: _type,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Workout type'),
            items: [
              for (final type in [_allTypes, ...Workout.types])
                DropdownMenuItem(value: type, child: Text(type)),
            ],
            onChanged: (value) => setState(() => _type = value ?? _allTypes),
          ),
          const SizedBox(height: 16),
          Expanded(child: _buildResults(visible)),
        ],
      ),
    );
  }

  Widget _buildResults(List<Workout> visible) {
    if (widget.loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final errorMessage = widget.errorMessage;
    if (errorMessage != null) {
      return ListView(
        children: [
          StatusPanel(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load workouts',
            message: errorMessage,
            actionLabel: 'Retry',
            onAction: widget.onRetry,
          ),
        ],
      );
    }

    if (visible.isEmpty) {
      final isFiltered = _type != _allTypes;
      return ListView(
        children: [
          const Divider(),
          StatusPanel(
            icon: Icons.history_rounded,
            title: isFiltered ? 'No matching workouts' : 'No workouts yet',
            message: isFiltered
                ? 'Choose another workout type to see more results.'
                : 'Log a workout from Home to start your history.',
          ),
        ],
      );
    }

    return ListView.builder(
      itemCount: visible.length,
      itemBuilder: (context, index) {
        final workout = visible[index];
        return Column(
          children: [
            if (index == 0) const Divider(),
            WorkoutTile(
              workout: workout,
              onTap: () => widget.onWorkoutTap(workout),
            ),
            const Divider(),
          ],
        );
      },
    );
  }
}
