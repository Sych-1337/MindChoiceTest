import 'package:firebase_auth/firebase_auth.dart';
import 'package:mind_choices_app/core/security/app_secure_keys.dart';
import 'package:mind_choices_app/core/security/secure_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// Stable anonymous id for aiback headers (`x-anonymous-id`, min 10 chars).
abstract final class AiRequestContext {
  static const _legacyInstallIdKey = 'mindchoices_install_id';
  static final _secureStorage = SecureStorageService();

  static Future<String> resolveAnonymousId() async {
    final authUid = FirebaseAuth.instance.currentUser?.uid;
    if (authUid != null && authUid.length >= 10) {
      return authUid;
    }

    final cached = await _secureStorage.read(AppSecureKeys.installId);
    if (cached != null && cached.length >= 10) {
      return cached;
    }

    final prefs = await SharedPreferences.getInstance();
    final legacy = prefs.getString(_legacyInstallIdKey);
    if (legacy != null && legacy.length >= 10) {
      await _secureStorage.write(AppSecureKeys.installId, legacy);
      await prefs.remove(_legacyInstallIdKey);
      return legacy;
    }

    final generated = const Uuid().v4();
    await _secureStorage.write(AppSecureKeys.installId, generated);
    await prefs.remove(_legacyInstallIdKey);
    return generated;
  }
}
