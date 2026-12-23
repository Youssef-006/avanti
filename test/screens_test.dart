import 'package:avanti/main.dart';
import 'package:avanti/models/workout.dart';
import 'package:avanti/screens/home_screen.dart';
import 'package:avanti/screens/login_screen.dart';
import 'package:avanti/screens/workout_details_screen.dart';
import 'package:avanti/screens/workout_form_screen.dart';
import 'package:avanti/screens/workout_history_screen.dart';
import 'package:avanti/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const narrowPhone = Size(320, 640);

  void useNarrowScreen(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = narrowPhone;
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetPhysicalSize);
  }

  Future<void> showScreen(
    WidgetTester tester,
    Widget screen, {
    double scale = 1,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: avantiTheme(),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  Workout sample(String type, {double? distance}) => Workout(
    id: type,
    type: type,
    durationMinutes: 25,
    distanceKm: distance,
    date: DateTime(2026, 12, 21),
    notes: 'Easy session.',
  );

  testWidgets('unconfigured startup explains Firebase setup', (tester) async {
    await tester.pumpWidget(const AvantiApp(firebaseReady: false));
    expect(find.text('Firebase setup required'), findsOneWidget);
  });

  testWidgets(
    'sign-in validates empty fields and toggles password visibility',
    (tester) async {
      useNarrowScreen(tester);
      await showScreen(tester, LoginScreen(onRegister: () {}));
      expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isTrue,
      );
      await tester.tap(find.byTooltip('Show password'));
      await tester.pumpAndSettle();
      expect(
        tester.widget<EditableText>(find.byType(EditableText).last).obscureText,
        isFalse,
      );

      await tester.tap(find.widgetWithText(FilledButton, 'Sign in'));
      await tester.pumpAndSettle();
      expect(find.text('Enter your email.'), findsOneWidget);
      expect(find.text('Enter your password.'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('home shows the empty summary on a narrow screen at large text', (
    tester,
  ) async {
    useNarrowScreen(tester);
    await showScreen(
      tester,
      Scaffold(
        body: HomeScreen(
          firstName: 'Mariam',
          workouts: const [],
          loading: false,
          onRetry: () {},
          onLogWorkout: () {},
          onHistory: () {},
          onWorkoutTap: (_) {},
        ),
      ),
      scale: 1.8,
    );
    expect(find.text('Hello, Mariam'), findsOneWidget);
    expect(find.text('0 min'), findsOneWidget);
    expect(find.text('0 km'), findsOneWidget);
    await tester.scrollUntilVisible(find.text('Your log is empty'), 120);
    expect(find.text('Your log is empty'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('history filters the live list by workout type', (tester) async {
    final run = sample('Running', distance: 3.5);
    final weights = sample('Weight Training');
    Workout? opened;
    await showScreen(
      tester,
      Scaffold(
        body: WorkoutHistoryScreen(
          workouts: [run, weights],
          loading: false,
          onRetry: () {},
          onWorkoutTap: (workout) => opened = workout,
        ),
      ),
    );
    expect(find.text('3.5 km'), findsOneWidget);
    await tester.tap(find.text('All types'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weight Training').last);
    await tester.pumpAndSettle();
    expect(find.text('Running'), findsNothing);
    expect(find.text('3.5 km'), findsNothing);
    await tester.tap(find.text('Weight Training').last);
    expect(opened, same(weights));
  });

  testWidgets(
    'workout form rejects invalid numbers and hides unused distance',
    (tester) async {
      useNarrowScreen(tester);
      await showScreen(tester, const WorkoutFormScreen(userId: 'test'));
      final duration = find.widgetWithText(TextFormField, 'Duration (min)');
      final distance = find.widgetWithText(
        TextFormField,
        'Distance (km, optional)',
      );
      await tester.enterText(duration, '0');
      await tester.enterText(distance, '-1');
      tester.view.viewInsets = const FakeViewPadding(bottom: 260);
      addTearDown(tester.view.resetViewInsets);
      FocusManager.instance.primaryFocus?.unfocus();
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Save workout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save workout'));
      await tester.pumpAndSettle();
      expect(
        find.text('Enter a positive whole number of minutes.'),
        findsOneWidget,
      );
      expect(find.text('Enter zero or a positive distance.'), findsOneWidget);

      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Running'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Weight Training').last);
      await tester.pumpAndSettle();
      expect(distance, findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('deletion asks for confirmation and can be canceled', (
    tester,
  ) async {
    await showScreen(
      tester,
      WorkoutDetailsScreen(
        userId: 'test',
        workout: sample('Running', distance: 2),
      ),
    );
    expect(find.text('Easy session.'), findsOneWidget);
    await tester.tap(find.text('Delete workout'));
    await tester.pumpAndSettle();
    expect(find.text('Delete workout?'), findsOneWidget);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(find.text('Workout details'), findsOneWidget);
    expect(find.text('Delete workout?'), findsNothing);
  });
}
