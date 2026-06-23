import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

class FirebaseAuthSession {
  const FirebaseAuthSession({
    required this.isSignedIn,
    this.uid,
    this.lastErrorCode,
    this.lastErrorMessage,
  });

  final bool isSignedIn;
  final String? uid;
  final String? lastErrorCode;
  final String? lastErrorMessage;

  bool get canUseFirestore => isSignedIn && uid != null;
}

abstract final class FirebaseAuthService {
  static const _retryDelays = [
    Duration(milliseconds: 400),
    Duration(milliseconds: 1200),
    Duration(milliseconds: 2500),
  ];

  static Future<FirebaseAuthSession> signInWithCustomToken(
    String token, {
    FirebaseAuth? auth,
  }) async {
    final instance = auth ?? FirebaseAuth.instance;
    try {
      final credential = await instance.signInWithCustomToken(token);
      final uid = credential.user?.uid ?? instance.currentUser?.uid;
      if (uid == null) {
        return const FirebaseAuthSession(isSignedIn: false);
      }
      debugPrint('Firebase custom token sign-in OK (uid: ${uid.substring(0, 8)}…)');
      return FirebaseAuthSession(isSignedIn: true, uid: uid);
    } on FirebaseAuthException catch (error) {
      debugPrint('Custom token sign-in failed: ${error.code}');
      return FirebaseAuthSession(
        isSignedIn: false,
        lastErrorCode: error.code,
        lastErrorMessage: error.message,
      );
    }
  }

  /// Ensures an anonymous Firebase session. Retries transient iOS `internal-error`.
  static Future<FirebaseAuthSession> ensureSignedIn({
    FirebaseAuth? auth,
    int maxAttempts = 4,
  }) async {
    final instance = auth ?? FirebaseAuth.instance;
    if (instance.currentUser != null) {
      return FirebaseAuthSession(isSignedIn: true, uid: instance.currentUser!.uid);
    }

    Object? lastError;
    String? lastCode;
    String? lastMessage;

    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      if (attempt > 0 && attempt - 1 < _retryDelays.length) {
        await Future<void>.delayed(_retryDelays[attempt - 1]);
      }

      try {
        final credential = await instance.signInAnonymously();
        final uid = credential.user?.uid ?? instance.currentUser?.uid;
        if (uid != null) {
          debugPrint('Firebase anonymous sign-in OK (uid: ${uid.substring(0, 8)}…)');
          return FirebaseAuthSession(isSignedIn: true, uid: uid);
        }
      } on FirebaseAuthException catch (error) {
        lastError = error;
        lastCode = error.code;
        lastMessage = error.message;
        debugPrint('Anonymous auth attempt ${attempt + 1} failed: ${error.code}');
        if (!_isRetryable(error.code)) break;
      } catch (error) {
        lastError = error;
        debugPrint('Anonymous auth attempt ${attempt + 1} failed: $error');
      }
    }

    if (lastError != null) {
      debugPrint('Anonymous Firebase auth unavailable. Cloud save disabled until fixed.');
      if (lastCode == 'operation-not-allowed' || lastCode == 'admin-restricted-operation') {
        debugPrint('Enable Anonymous sign-in in Firebase Console → Authentication → Sign-in method.');
      }
    }

    return FirebaseAuthSession(
      isSignedIn: false,
      lastErrorCode: lastCode,
      lastErrorMessage: lastMessage ?? lastError?.toString(),
    );
  }

  static Future<void> signOut({FirebaseAuth? auth}) async {
    final instance = auth ?? FirebaseAuth.instance;
    await instance.signOut();
    debugPrint('Firebase signed out — next bootstrap will create a new anonymous account.');
  }

  static bool _isRetryable(String code) {
    return code == 'internal-error' ||
        code == 'network-request-failed' ||
        code == 'too-many-requests';
  }

  static String userFacingAuthMessage(FirebaseAuthSession session) {
    if (session.canUseFirestore) return '';

    return switch (session.lastErrorCode) {
      'operation-not-allowed' || 'admin-restricted-operation' =>
        'Cloud save is off: enable Anonymous sign-in in Firebase Console (Authentication → Sign-in method), then restart the app.',
      'network-request-failed' =>
        'No network connection. Your heroine was saved on this device only.',
      'internal-error' =>
        'Firebase is still initializing. Fully restart the app (press R in terminal or stop and run again).',
      _ =>
        'Cloud account is not ready yet. Your heroine was saved on this device. Restart the app and try again.',
    };
  }
}
