import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mind_choices_app/core/security/app_secure_keys.dart';
import 'package:mind_choices_app/core/security/secure_storage_service.dart';
import 'package:mind_choices_app/core/platform/app_platform.dart';
import 'package:mind_choices_app/core/utils/recovery_code.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_legacy_migration.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';
import 'package:mind_choices_app/features/bootstrap/domain/user_profile.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:shared_preferences/shared_preferences.dart';

class RecoveryCodeLookup {
  const RecoveryCodeLookup({
    required this.authUid,
    this.platform,
  });

  final String authUid;
  final AppPlatform? platform;
}

class UserRepository {
  UserRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    SharedPreferences? prefs,
    SecureStorageService? secureStorage,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _prefs = prefs,
        _secureStorage = secureStorage ?? SecureStorageService();

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final SharedPreferences? _prefs;
  final SecureStorageService _secureStorage;

  static const _legacyRecoveryCodeKey = 'mindchoices_recovery_code';

  String? get currentAuthUid => _auth.currentUser?.uid;

  Future<UserProfile> ensureProfile() async {
    final authUid = currentAuthUid;
    if (authUid == null) {
      throw StateError('Firebase anonymous session is required before creating a profile.');
    }

    final platform = AppPlatform.current;
    final userRef = FirestorePaths.userDoc(authUid);
    final existing = await userRef.get();
    if (existing.exists) {
      final profile = UserProfile.fromFirestore(existing);
      await _cacheRecoveryCode(profile);
      return profile;
    }

    final legacy = await FirestoreLegacyMigration.findLegacyUserDoc(authUid);
    if (legacy != null) {
      final profile = UserProfile.fromFirestore(legacy);
      await userRef.set(profile.toMap(), SetOptions(merge: true));
      await _cacheRecoveryCode(profile);
      return profile;
    }

    for (var attempt = 0; attempt < 12; attempt++) {
      final code = RecoveryCode.generate();
      final codeRef = FirestorePaths.recoveryCodeDoc(code);

      try {
        final profile = await _firestore.runTransaction<UserProfile>((tx) async {
          final codeSnap = await tx.get(codeRef);
          if (codeSnap.exists) {
            throw _RecoveryCodeCollision();
          }

          final profile = UserProfile(
            authUid: authUid,
            platform: platform,
            recoveryCode: code,
            createdAt: DateTime.now(),
          );

          tx.set(userRef, profile.toMap(forCreate: true));
          tx.set(codeRef, {
            'authUid': authUid,
            'platform': platform.slug,
            'createdAt': FieldValue.serverTimestamp(),
          });
          return profile;
        });

        await _cacheRecoveryCode(profile);
        return profile;
      } on _RecoveryCodeCollision {
        continue;
      }
    }

    throw StateError('Could not allocate a unique recovery code.');
  }

  Future<UserProfile> updatePreferences({
    String? preferredName,
    AgeRange? ageRange,
    NarrativeVoice? narrativeVoice,
    String? locale,
  }) async {
    final authUid = currentAuthUid;
    if (authUid == null) {
      throw StateError('Not authenticated.');
    }

    final userRef = FirestorePaths.userDoc(authUid);
    final existing = await userRef.get();
    final base = existing.exists
        ? UserProfile.fromFirestore(existing)
        : await ensureProfile();

    final updated = base.copyWith(
      preferredName: preferredName ?? base.preferredName,
      ageRange: ageRange ?? base.ageRange,
      narrativeVoice: narrativeVoice ?? base.narrativeVoice,
      locale: locale ?? base.locale,
      platform: AppPlatform.current,
    );

    await userRef.set(updated.toMap(), SetOptions(merge: true));
    await _cacheRecoveryCode(updated);
    return updated;
  }

  Future<String?> getCachedRecoveryCode() async {
    final secure = await _secureStorage.read(AppSecureKeys.recoveryCode);
    if (secure != null && secure.isNotEmpty) return secure;

    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyRecoveryCodeKey);
    if (legacy == null || legacy.isEmpty) return null;

    await _secureStorage.write(AppSecureKeys.recoveryCode, legacy);
    await prefs.remove(_legacyRecoveryCodeKey);
    return legacy;
  }

  Future<UserProfile?> loadProfileFor(String authUid) async {
    final snap = await FirestorePaths.userDoc(authUid).get();
    if (snap.exists) {
      return UserProfile.fromFirestore(snap);
    }

    final legacy = await FirestoreLegacyMigration.findLegacyUserDoc(authUid);
    if (legacy == null) return null;
    return UserProfile.fromFirestore(legacy);
  }

  Future<void> cacheProfile(UserProfile profile) async {
    await _cacheRecoveryCode(profile);
  }

  Future<RecoveryCodeLookup?> lookupRecoveryCode(String rawCode) async {
    final code = RecoveryCode.normalize(rawCode);
    if (code == null) return null;

    final snap = await FirestorePaths.recoveryCodeDoc(code).get();
    if (!snap.exists) return null;

    final data = snap.data();
    if (data == null) return null;

    final authUid = data['authUid'] as String?;
    if (authUid == null) return null;

    return RecoveryCodeLookup(
      authUid: authUid,
      platform: AppPlatform.tryParse(data['platform'] as String?),
    );
  }

  Future<void> _cacheRecoveryCode(UserProfile profile) async {
    await _secureStorage.write(AppSecureKeys.recoveryCode, profile.recoveryCode);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.remove(_legacyRecoveryCodeKey);
  }
}

class _RecoveryCodeCollision implements Exception {}
