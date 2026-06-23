import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/firebase_options.dart';

abstract final class FirebaseInitializer {
  static FirebaseAuthSession? lastSession;

  static Future<FirebaseAuthSession> initialize() async {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );

    lastSession = await FirebaseAuthService.ensureSignedIn();
    if (lastSession!.canUseFirestore) {
      debugPrint('Firebase cloud sync ready.');
    } else {
      debugPrint(
        'Firebase cloud sync disabled: ${lastSession!.lastErrorCode ?? 'unknown'}',
      );
    }
    return lastSession!;
  }
}
