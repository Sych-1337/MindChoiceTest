import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mind_choices_app/core/platform/app_platform.dart';

/// Firestore layout (platform-independent):
/// users/{authUid}
/// users/{authUid}/heroines/{heroineId}
/// users/{authUid}/coaching_chats/{chatId}/messages/{messageId}
/// users/{authUid}/story_sessions/{sessionId}
/// recovery_codes/{code}  →  { authUid, platform?, createdAt }
///
/// Legacy (read-only migration): platforms/{android|ios|web}/users/{authUid}/…
abstract final class FirestorePaths {
  static const users = 'users';
  static const recoveryCodes = 'recovery_codes';
  static const _legacyPlatforms = 'platforms';
  static const _legacyUsers = 'users';
  static const _heroines = 'heroines';
  static const _media = 'media';

  static DocumentReference<Map<String, dynamic>> userDoc(String authUid) {
    return FirebaseFirestore.instance.collection(users).doc(authUid);
  }

  static CollectionReference<Map<String, dynamic>> userHeroines(String authUid) {
    return userDoc(authUid).collection(_heroines);
  }

  static CollectionReference<Map<String, dynamic>> userMedia(String authUid) {
    return userDoc(authUid).collection(_media);
  }

  static CollectionReference<Map<String, dynamic>> userCoachingChats(String authUid) {
    return userDoc(authUid).collection('coaching_chats');
  }

  static CollectionReference<Map<String, dynamic>> chatMessages(String authUid, String chatId) {
    return userCoachingChats(authUid).doc(chatId).collection('messages');
  }

  static CollectionReference<Map<String, dynamic>> userStorySessions(String authUid) {
    return userDoc(authUid).collection('story_sessions');
  }

  static CollectionReference<Map<String, dynamic>> userStoryChoices(String authUid) {
    return userDoc(authUid).collection('story_choices');
  }

  static CollectionReference<Map<String, dynamic>> userReflections(String authUid) {
    return userDoc(authUid).collection('reflections');
  }

  static DocumentReference<Map<String, dynamic>> recoveryCodeDoc(String code) {
    return FirebaseFirestore.instance.collection(recoveryCodes).doc(code);
  }

  static DocumentReference<Map<String, dynamic>> legacyUserDoc(AppPlatform platform, String authUid) {
    return FirebaseFirestore.instance
        .collection(_legacyPlatforms)
        .doc(platform.slug)
        .collection(_legacyUsers)
        .doc(authUid);
  }

  static CollectionReference<Map<String, dynamic>> legacyUserHeroines(
    AppPlatform platform,
    String authUid,
  ) {
    return legacyUserDoc(platform, authUid).collection(_heroines);
  }

  static CollectionReference<Map<String, dynamic>> legacyUserCoachingChats(
    AppPlatform platform,
    String authUid,
  ) {
    return legacyUserDoc(platform, authUid).collection('coaching_chats');
  }

  static CollectionReference<Map<String, dynamic>> legacyChatMessages(
    AppPlatform platform,
    String authUid,
    String chatId,
  ) {
    return legacyUserCoachingChats(platform, authUid).doc(chatId).collection('messages');
  }

  static CollectionReference<Map<String, dynamic>> legacyUserStorySessions(
    AppPlatform platform,
    String authUid,
  ) {
    return legacyUserDoc(platform, authUid).collection('story_sessions');
  }
}
