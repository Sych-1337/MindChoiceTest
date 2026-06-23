import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mind_choices_app/core/platform/app_platform.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';

class UserProfile {
  const UserProfile({
    required this.authUid,
    required this.platform,
    required this.recoveryCode,
    this.preferredName,
    this.ageRange,
    this.narrativeVoice,
    this.locale,
    this.createdAt,
    this.updatedAt,
  });

  final String authUid;
  final AppPlatform platform;
  final String recoveryCode;
  final String? preferredName;
  final AgeRange? ageRange;
  final NarrativeVoice? narrativeVoice;
  final String? locale;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  Map<String, Object?> toMap({bool forCreate = false}) {
    return {
      'authUid': authUid,
      'platform': platform.slug,
      'recoveryCode': recoveryCode,
      if (preferredName != null) 'preferredName': preferredName,
      if (ageRange != null) 'ageRange': ageRange!.value,
      if (narrativeVoice != null) 'narrativeVoice': narrativeVoice!.value,
      if (locale != null) 'locale': locale,
      if (forCreate) 'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserProfile.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return UserProfile(
      authUid: data['authUid'] as String? ?? doc.id,
      platform: AppPlatform.tryParse(data['platform'] as String?) ?? AppPlatform.web,
      recoveryCode: data['recoveryCode'] as String? ?? '',
      preferredName: data['preferredName'] as String?,
      ageRange: _parseEnum(AgeRange.values, data['ageRange'] as String?),
      narrativeVoice: _parseEnum(NarrativeVoice.values, data['narrativeVoice'] as String?),
      locale: data['locale'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate(),
    );
  }

  UserProfile copyWith({
    String? preferredName,
    AgeRange? ageRange,
    NarrativeVoice? narrativeVoice,
    String? locale,
    AppPlatform? platform,
  }) {
    return UserProfile(
      authUid: authUid,
      platform: platform ?? this.platform,
      recoveryCode: recoveryCode,
      preferredName: preferredName ?? this.preferredName,
      ageRange: ageRange ?? this.ageRange,
      narrativeVoice: narrativeVoice ?? this.narrativeVoice,
      locale: locale ?? this.locale,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

T? _parseEnum<T>(List<T> values, String? raw) {
  if (raw == null) return null;
  for (final value in values) {
    if ((value as dynamic).value == raw) return value;
  }
  return null;
}
