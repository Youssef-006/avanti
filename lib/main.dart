import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';

import 'auth_gate.dart';
import 'firebase_options.dart';
import 'theme/app_theme.dart';
import 'widgets/app_widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  var firebaseReady = false;
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    firebaseReady = true;
  } on FirebaseException catch (error) {
    debugPrint('Firebase initialization: ${error.code}');
  } on Exception catch (error) {
    debugPrint('Firebase initialization: $error');
  }
  runApp(AvantiApp(firebaseReady: firebaseReady));
}

class AvantiApp extends StatelessWidget {
  const AvantiApp({super.key, required this.firebaseReady});

  final bool firebaseReady;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Avanti',
      debugShowCheckedModeBanner: false,
      theme: avantiTheme(),
      themeMode: ThemeMode.light,
      home: firebaseReady
          ? const AuthGate()
          : const Scaffold(
              body: AuthLayout(
                children: [
                  AvantiWordmark(large: true),
                  SizedBox(height: 38),
                  StatusPanel(
                    icon: Icons.cloud_off_outlined,
                    title: 'Firebase setup required',
                    message: 'Connect Avanti to your Firebase project, then restart the app. See the project README for setup steps.',
                  ),
                ],
              ),
            ),
    );
  }
}
