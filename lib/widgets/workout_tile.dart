import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../theme/app_theme.dart';

IconData workoutIcon(String type) {
  switch (type) {
    case 'Running':
      return Icons.directions_run_rounded;
    case 'Walking':
      return Icons.directions_walk_rounded;
    case 'Cycling':
      return Icons.directions_bike_rounded;
    case 'Weight Training':
      return Icons.fitness_center_rounded;
    case 'Football':
      return Icons.sports_soccer_rounded;
    default:
      return Icons.sports_rounded;
  }
}

class WorkoutTile extends StatelessWidget {
  const WorkoutTile({super.key, required this.workout, required this.onTap});

  final Workout workout;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final date = MaterialLocalizations.of(context)
        .formatMediumDate(workout.date);
    final distanceKm = workout.distanceKm;

    return ListTile(
      onTap: onTap,
      contentPadding: EdgeInsets.zero,
      minVerticalPadding: 12,
      horizontalTitleGap: 12,
      leading: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AvantiColors.surface,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(workoutIcon(workout.type), color: AvantiColors.ink),
      ),
      title: Text(workout.type, style: text.titleMedium),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            date,
            style: text.bodyMedium?.copyWith(color: AvantiColors.muted),
          ),
          const SizedBox(height: 3),
          Wrap(
            spacing: 12,
            children: [
              Text(
                formatDuration(workout.durationMinutes),
                style: text.bodyMedium,
              ),
              if (distanceKm != null)
                Text(
                  '${formatDistance(distanceKm)} km',
                  style: text.bodyMedium,
                ),
            ],
          ),
        ],
      ),
      trailing: const Icon(Icons.chevron_right, color: AvantiColors.muted),
    );
  }
}
