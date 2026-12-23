import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';

import '../models/workout.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_widgets.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'workout_details_screen.dart';
import 'workout_form_screen.dart';
import 'workout_history_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key, required this.user});

  final User user;

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final _firestore = FirestoreService();
  late var _workouts = _firestore.watchWorkouts(widget.user.uid);
  late var _profile = _firestore.watchProfile(widget.user.uid);
  int _tab = 0;

  void _retryWorkouts() {
    setState(() => _workouts = _firestore.watchWorkouts(widget.user.uid));
  }

  void _retryProfile() {
    setState(() => _profile = _firestore.watchProfile(widget.user.uid));
  }

  String? _workoutErrorMessage(Object? error) {
    if (error == null) return null;
    if (error is FirebaseException) {
      debugPrint('Avanti workout feed: ${error.code}');
      switch (error.code) {
        case 'permission-denied':
        case 'unauthenticated':
        case 'user-token-expired':
          return 'Refresh your session by logging out and signing in again.';
        case 'unavailable':
        case 'deadline-exceeded':
        case 'network-request-failed':
          return 'Check your connection and try again.';
      }
    } else {
      debugPrint('Avanti workout feed: ${error.runtimeType}');
    }
    return 'Avanti could not read your workouts. Try again.';
  }

  Future<void> _logWorkout() async {
    final saved = await Navigator.push<Workout>(
      context,
      MaterialPageRoute(
        builder: (_) => WorkoutFormScreen(userId: widget.user.uid),
      ),
    );
    if (!mounted || saved == null) return;
    showMessage(context, 'Workout saved.');
  }

  Future<void> _openWorkout(Workout workout) async {
    final deleted = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            WorkoutDetailsScreen(userId: widget.user.uid, workout: workout),
      ),
    );
    if (!mounted || deleted != true) return;
    showMessage(context, 'Workout deleted.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const AvantiWordmark(),
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: SafeArea(
        top: false,
        bottom: false,
        child: StreamBuilder<Map<String, dynamic>?>(
          stream: _profile,
          builder: (context, profileSnapshot) {
            final profile = profileSnapshot.data;
            final name = (profile?['name'] as String? ?? '').trim();
            final firstName = name.split(RegExp(r'\s+')).first;

            // A single live workout query supplies all three tabs.
            return StreamBuilder<List<Workout>>(
              stream: _workouts,
              builder: (context, workoutsSnapshot) {
                final workouts = workoutsSnapshot.data ?? [];
                final loading =
                    workoutsSnapshot.connectionState == ConnectionState.waiting;
                final errorMessage = _workoutErrorMessage(
                  workoutsSnapshot.error,
                );

                return IndexedStack(
                  index: _tab,
                  children: [
                    HomeScreen(
                      firstName: firstName,
                      workouts: workouts,
                      loading: loading,
                      errorMessage: errorMessage,
                      onRetry: _retryWorkouts,
                      onLogWorkout: _logWorkout,
                      onHistory: () => setState(() => _tab = 1),
                      onWorkoutTap: _openWorkout,
                    ),
                    WorkoutHistoryScreen(
                      workouts: workouts,
                      loading: loading,
                      errorMessage: errorMessage,
                      onRetry: _retryWorkouts,
                      onWorkoutTap: _openWorkout,
                    ),
                    ProfileScreen(
                      user: widget.user,
                      name: name,
                      profileExists: profile != null,
                      profileLoading:
                          profileSnapshot.connectionState ==
                          ConnectionState.waiting,
                      profileError: profileSnapshot.hasError,
                      totals: WorkoutTotals.fromWorkouts(workouts),
                      workoutsLoading: loading,
                      workoutsErrorMessage: errorMessage,
                      onRetryProfile: _retryProfile,
                      onRetryWorkouts: _retryWorkouts,
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AvantiColors.line)),
        ),
        child: BottomNavigationBar(
          elevation: 0,
          backgroundColor: AvantiColors.white,
          currentIndex: _tab,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AvantiColors.orangeText,
          unselectedItemColor: AvantiColors.muted,
          selectedFontSize: 12,
          unselectedFontSize: 12,
          onTap: (index) => setState(() => _tab = index),
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded, color: AvantiColors.orange),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.list_alt_outlined),
              activeIcon: Icon(
                Icons.list_alt_rounded,
                color: AvantiColors.orange,
              ),
              label: 'Activity',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(
                Icons.person_rounded,
                color: AvantiColors.orange,
              ),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
