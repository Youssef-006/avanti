import 'package:avanti/models/workout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Workout workout(DateTime date, int minutes, [double? distance]) {
    return Workout(
      id: 'test',
      type: 'Running',
      durationMinutes: minutes,
      distanceKm: distance,
      date: date,
      notes: '',
    );
  }

  test('weekly totals include Monday through Sunday in local time', () {
    final workouts = [
      workout(DateTime(2026, 3, 1, 23, 59), 60, 6),
      workout(DateTime(2026, 3, 2), 30, 3.25),
      workout(DateTime(2026, 3, 8, 23, 59), 45),
      workout(DateTime(2026, 3, 9), 90, 10),
    ];
    final week = WorkoutTotals.fromWorkouts(
      workouts,
      weekOf: DateTime(2026, 3, 8),
    );
    final allTime = WorkoutTotals.fromWorkouts(workouts);

    expect(week.count, 2);
    expect(week.minutes, 75);
    expect(week.distance, 3.25);
    expect(allTime.count, 4);
    expect(allTime.minutes, 225);
    expect(allTime.distance, 19.25);
  });

  test('empty totals and display formatting use explicit units', () {
    final totals = WorkoutTotals.fromWorkouts([]);
    expect(totals.count, 0);
    expect(formatDuration(totals.minutes), '0 min');
    expect(formatDistance(totals.distance), '0');
    expect(formatDuration(75), '1 h 15 min');
    expect(formatDistance(100), '100');
    expect(formatDistance(4.5), '4.5');
  });

  test('distance is available for the three applicable activities', () {
    expect(Workout.types.where(Workout.supportsDistance), [
      'Running',
      'Walking',
      'Cycling',
    ]);
  });
}
