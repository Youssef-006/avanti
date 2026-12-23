import 'package:firebase_core/firebase_core.dart';

// Android can load options from the native resources built from
// google-services.json. For FlutterFire CLI setup, import the generated
// firebase_options.dart in main.dart instead. See the README.
abstract final class DefaultFirebaseOptions {
  static FirebaseOptions? get currentPlatform => null;
}
