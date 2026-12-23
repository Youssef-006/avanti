import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import '../widgets/workout_tile.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.firstName,
    required this.workouts,
    required this.loading,
    this.errorMessage,
    required this.onRetry,
    required this.onLogWorkout,
    required this.onHistory,
    required this.onWorkoutTap,
  });

  final String firstName;
  final List<Workout> workouts;
  final bool loading;
  final String? errorMessage;
  final VoidCallback onRetry;
  final VoidCallback onLogWorkout;
  final VoidCallback onHistory;
  final ValueChanged<Workout> onWorkoutTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final now = DateTime.now();
    final date = MaterialLocalizations.of(context).formatFullDate(now);
    final recentWorkouts = workouts.take(3);
    final errorMessage = this.errorMessage;
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 22),
      children: [
        Text(date, style: text.bodyMedium?.copyWith(color: AvantiColors.muted)),
        const SizedBox(height: 7),
        Text(
          firstName.isEmpty ? 'Hello there' : 'Hello, $firstName',
          style: text.headlineLarge,
        ),
        const SizedBox(height: 26),
        _WeekSummary(
          date: now,
          totals: WorkoutTotals.fromWorkouts(workouts, weekOf: now),
          loading: loading,
          hasError: errorMessage != null,
        ),
        const SizedBox(height: 16),
        ActionButton(
          label: 'Log workout',
          icon: Icons.add_rounded,
          onPressed: onLogWorkout,
        ),
        const SizedBox(height: 25),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Text('Recent workouts', style: text.titleLarge),
            ),
            TextButton(onPressed: onHistory, child: const Text('View history')),
          ],
        ),
        const Divider(),
        if (loading)
          const Padding(
            padding: EdgeInsets.only(top: 22),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (errorMessage != null)
          StatusPanel(
            icon: Icons.cloud_off_outlined,
            title: 'Could not load workouts',
            message: errorMessage,
            actionLabel: 'Retry',
            onAction: onRetry,
          )
        else if (workouts.isEmpty)
          const StatusPanel(
            icon: Icons.fitness_center_outlined,
            title: 'Your log is empty',
            message: 'Log your first workout to see it here.',
          )
        else
          for (final workout in recentWorkouts) ...[
            WorkoutTile(workout: workout, onTap: () => onWorkoutTap(workout)),
            const Divider(),
          ],
      ],
    );
  }
}

class _WeekSummary extends StatelessWidget {
  const _WeekSummary({
    required this.date,
    required this.totals,
    required this.loading,
    required this.hasError,
  });

  final DateTime date;
  final WorkoutTotals totals;
  final bool loading;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final localizations = MaterialLocalizations.of(context);
    final monday = date.day - (date.weekday - DateTime.monday);
    final start = DateTime(date.year, date.month, monday);
    final end = DateTime(date.year, date.month, monday + 6);
    final dates =
        '${localizations.formatShortMonthDay(start)} – ${localizations.formatShortMonthDay(end)}';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AvantiColors.surface,
        border: Border.all(color: AvantiColors.line),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: 4,
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('This week', style: text.titleMedium),
              Text(
                dates,
                style: text.bodyMedium?.copyWith(color: AvantiColors.muted),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const Divider(),
          const SizedBox(height: 14),
          if (loading)
            const LinearProgressIndicator()
          else if (hasError)
            Text(
              'Weekly totals unavailable',
              style: text.bodyMedium?.copyWith(color: AvantiColors.muted),
            )
          else
            LayoutBuilder(
              builder: (context, constraints) {
                final textScale =
                    MediaQuery.textScalerOf(context).scale(16) / 16;
                final columns = constraints.maxWidth / textScale < 248 ? 1 : 3;
                final width =
                    (constraints.maxWidth - (columns - 1) * 12) / columns;
                return Wrap(
                  spacing: 12,
                  runSpacing: 13,
                  children: [
                    SizedBox(
                      width: width,
                      child: _Metric(
                        value: '${totals.count}',
                        label: 'Workouts',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _Metric(
                        value: formatDuration(totals.minutes),
                        label: 'Duration',
                      ),
                    ),
                    SizedBox(
                      width: width,
                      child: _Metric(
                        value: '${formatDistance(totals.distance)} km',
                        label: 'Distance',
                      ),
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: text.titleLarge?.copyWith(color: AvantiColors.orangeText),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: text.bodyMedium?.copyWith(color: AvantiColors.muted),
        ),
      ],
    );
  }
}
