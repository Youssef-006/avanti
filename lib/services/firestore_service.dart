import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/workout.dart';

class FirestoreService {
  final _database = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _users =>
      _database.collection('users');
  CollectionReference<Map<String, dynamic>> get _workouts =>
      _database.collection('workouts');

  Future<void> createProfile(String uid, String name, String email) async {
    await _users.doc(uid).set({
      'name': name,
      'email': email,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<Map<String, dynamic>?> watchProfile(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) => snapshot.data());
  }

  Future<void> updateName(String uid, String name) async {
    await _users.doc(uid).update({'name': name});
  }

  Stream<List<Workout>> watchWorkouts(String uid) async* {
    // The ownership query matches the Firestore rules. Sort locally.
    final query = _workouts.where('userId', isEqualTo: uid);
    try {
      await for (final snapshot in query.snapshots()) {
        yield _sortedWorkouts(snapshot);
      }
    } on FirebaseException catch (error) {
      final auth = FirebaseAuth.instance;
      final user = auth.currentUser;
      if (error.code != 'permission-denied' ||
          user == null ||
          user.uid != uid) {
        rethrow;
      }

      // Email verification can change in a different browser tab. Firestore
      // checks the claim in the token, so refresh it before retrying once.
      await user.getIdToken(true);
      if (auth.currentUser?.uid != uid) return;
      yield* query.snapshots().map(_sortedWorkouts);
    }
  }

  List<Workout> _sortedWorkouts(QuerySnapshot<Map<String, dynamic>> snapshot) {
    final workouts = snapshot.docs.map(Workout.fromDocument).toList();
    final pendingTimestamp = DateTime.fromMillisecondsSinceEpoch(0);
    workouts.sort((first, second) {
      final byDate = second.date.compareTo(first.date);
      if (byDate != 0) return byDate;
      // A pending local write may still be waiting for its server timestamp.
      final firstCreated = first.createdAt ?? pendingTimestamp;
      final secondCreated = second.createdAt ?? pendingTimestamp;
      final byCreation = secondCreated.compareTo(firstCreated);
      if (byCreation != 0) return byCreation;
      return first.id.compareTo(second.id);
    });
    return workouts;
  }

  Future<void> addWorkout(String uid, Workout workout) async {
    await _workouts.add({
      ...workout.toFields(),
      'userId': uid,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> updateWorkout(Workout workout) async {
    await _workouts.doc(workout.id).update(workout.toFields());
  }

  Future<void> deleteWorkout(String id) async {
    await _workouts.doc(id).delete();
  }
}
