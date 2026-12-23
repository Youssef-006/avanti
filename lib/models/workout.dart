import 'package:cloud_firestore/cloud_firestore.dart';

class Workout {
  const Workout({
    required this.id,
    required this.type,
    required this.durationMinutes,
    required this.distanceKm,
    required this.date,
    required this.notes,
    this.createdAt,
  });

  final String id;
  final String type;
  final int durationMinutes;
  final double? distanceKm;
  final DateTime date;
  final String notes;
  final DateTime? createdAt;

  static const types = [
    'Running',
    'Walking',
    'Cycling',
    'Weight Training',
    'Football',
    'Other',
  ];

  static bool supportsDistance(String type) {
    return type == 'Running' || type == 'Walking' || type == 'Cycling';
  }

  factory Workout.fromDocument(
    QueryDocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data();
    return Workout(
      id: doc.id,
      type: data['type'] as String,
      durationMinutes: data['durationMinutes'] as int,
      distanceKm: (data['distanceKm'] as num?)?.toDouble(),
      date: (data['date'] as Timestamp).toDate(),
      notes: data['notes'] as String? ?? '',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toFields() {
    return {
      'type': type,
      'durationMinutes': durationMinutes,
      'distanceKm': distanceKm,
      'date': Timestamp.fromDate(date),
      'notes': notes,
    };
  }
}

class WorkoutTotals {
  const WorkoutTotals({
    required this.count,
    required this.minutes,
    required this.distance,
  });

  final int count;
  final int minutes;
  final double distance;

  factory WorkoutTotals.fromWorkouts(
    List<Workout> workouts, {
    DateTime? weekOf,
  }) {
    DateTime? start;
    DateTime? end;
    if (weekOf != null) {
      final monday = weekOf.day - (weekOf.weekday - DateTime.monday);
      // Use calendar days so the boundaries stay at midnight across DST.
      start = DateTime(weekOf.year, weekOf.month, monday);
      end = DateTime(weekOf.year, weekOf.month, monday + 7);
    }

    var count = 0;
    var minutes = 0;
    var distance = 0.0;
    for (final workout in workouts) {
      if (start != null &&
          (workout.date.isBefore(start) || !workout.date.isBefore(end!))) {
        continue;
      }
      count++;
      minutes += workout.durationMinutes;
      distance += workout.distanceKm ?? 0;
    }

    return WorkoutTotals(count: count, minutes: minutes, distance: distance);
  }
}

String formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final remaining = minutes % 60;
  if (hours == 0) return '$minutes min';
  if (remaining == 0) return '$hours h';
  return '$hours h $remaining min';
}

String formatDistance(double distance) {
  final rounded = distance.toStringAsFixed(2);
  if (rounded.contains('e')) return rounded;
  return rounded.replaceFirst(RegExp(r'\.?0+$'), '');
}
