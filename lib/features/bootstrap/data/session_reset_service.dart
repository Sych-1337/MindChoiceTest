import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_cloud_storage.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage.dart';
import 'package:mind_choices_app/core/security/secure_storage_service.dart';
import 'package:mind_choices_app/features/bootstrap/data/user_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionResetResult {
  const SessionResetResult({
    required this.signedOut,
    this.previousAuthUid,
    this.cloudDataDeleted = false,
    this.cloudDeleteError,
  });

  final bool signedOut;
  final String? previousAuthUid;
  final bool cloudDataDeleted;
  final String? cloudDeleteError;
}

/// Clears local app state and signs out Firebase so the next bootstrap uses a fresh anonymous account.
class SessionResetService {
  SessionResetService({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    UserRepository? userRepository,
    SharedPreferences? prefs,
    SecureStorageService? secureStorage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _users = userRepository ?? UserRepository(prefs: prefs),
        _prefs = prefs,
        _secureStorage = secureStorage ?? SecureStorageService();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final UserRepository _users;
  final SharedPreferences? _prefs;
  final SecureStorageService _secureStorage;

  Future<SessionResetResult> reset({bool deleteCloudData = true}) async {
    final previousAuthUid = _auth.currentUser?.uid;
    String? cloudDeleteError;
    var cloudDataDeleted = false;

    if (deleteCloudData && previousAuthUid != null) {
      try {
        await _deleteCloudUserData(previousAuthUid);
        cloudDataDeleted = true;
      } catch (error, stack) {
        cloudDeleteError = error.toString();
        debugPrint('SessionResetService: cloud delete failed: $error\n$stack');
      }
    }

    await _clearLocalPrefs();
    await _secureStorage.clearAppSecrets();
    await FirebaseAuthService.signOut(auth: _auth);

    return SessionResetResult(
      signedOut: true,
      previousAuthUid: previousAuthUid,
      cloudDataDeleted: cloudDataDeleted,
      cloudDeleteError: cloudDeleteError,
    );
  }

  Future<void> _clearLocalPrefs() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final keys = prefs.getKeys().where((key) => key.startsWith('mindchoices_'));
    for (final key in keys) {
      await prefs.remove(key);
    }
  }

  Future<void> _deleteCloudUserData(String authUid) async {
    final recoveryCode = await _users.getCachedRecoveryCode();
    if (recoveryCode == null) {
      final profile = await _users.loadProfileFor(authUid);
      if (profile != null) {
        await _deleteRecoveryCode(profile.recoveryCode);
      }
    } else {
      await _deleteRecoveryCode(recoveryCode);
    }

    await _deleteCoachingChats(authUid);
    await _deleteHeroinePortraits(authUid);
    await _deleteCollection(FirestorePaths.userHeroines(authUid));
    await _deleteCollection(FirestorePaths.userStorySessions(authUid));
    await _deleteCollection(FirestorePaths.userStoryChoices(authUid));
    await _deleteCollection(FirestorePaths.userReflections(authUid));
    await _deleteCollection(FirestorePaths.userMedia(authUid));
    await FirestorePaths.userDoc(authUid).delete();
  }

  Future<void> _deleteCoachingChats(String authUid) async {
    final chats = await FirestorePaths.userCoachingChats(authUid).get();
    for (final chat in chats.docs) {
      await _deleteCollection(FirestorePaths.chatMessages(authUid, chat.id));
      await chat.reference.delete();
    }
  }

  Future<void> _deleteHeroinePortraits(String authUid) async {
    final heroines = await FirestorePaths.userHeroines(authUid).get();
    for (final doc in heroines.docs) {
      final storagePath = doc.data()['portraitStoragePath'] as String?;
      final storageUri = doc.data()['portraitStorageUri'] as String?;
      await HeroinePortraitCloudStorage.deletePortrait(
        storageUri: storageUri,
        storagePath: storagePath,
      );
      await HeroinePortraitStorage.deleteLocalPortraitById(doc.id);
    }
  }

  Future<void> _deleteRecoveryCode(String code) async {
    if (code.isEmpty) return;
    await FirestorePaths.recoveryCodeDoc(code).delete();
  }

  Future<void> _deleteCollection(CollectionReference<Map<String, dynamic>> ref) async {
    while (true) {
      final snap = await ref.limit(200).get();
      if (snap.docs.isEmpty) return;

      final batch = _firestore.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    }
  }
}
