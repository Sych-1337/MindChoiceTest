import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

abstract final class HeroineFirestoreMapper {
  static Map<String, Object?> toMap(Heroine heroine, {required bool isActive}) {
    return {
      'isActive': isActive,
      'lifeArea': heroine.lifeArea.value,
      'currentState': heroine.currentState.value,
      'desiredStrength': heroine.desiredStrength.value,
      'archetype': heroine.archetype.value,
      'storyWorld': heroine.storyWorld.value,
      'heroineName': heroine.heroineName,
      'chapterTitle': heroine.chapterTitle,
      'aiProfile': heroine.aiProfile,
      'openingLine': heroine.openingLine,
      if (heroine.reflectionPrompt != null) 'reflectionPrompt': heroine.reflectionPrompt,
      if (heroine.reflectionOptions.isNotEmpty) 'reflectionOptions': heroine.reflectionOptions,
      if (heroine.traits.isNotEmpty) 'traits': heroine.traits,
      if (heroine.worldAtmosphere != null) 'worldAtmosphere': heroine.worldAtmosphere,
      if (heroine.strengthJourney != null) 'strengthJourney': heroine.strengthJourney,
      if (heroine.innerTension != null) 'innerTension': heroine.innerTension,
      if (heroine.customizationCompletedAt != null)
        'customizationCompletedAt': heroine.customizationCompletedAt,
      if (heroine.portraitGeneratedAt != null) 'portraitGeneratedAt': heroine.portraitGeneratedAt,
      if (heroine.portraitStoragePath != null) 'portraitStoragePath': heroine.portraitStoragePath,
      if (heroine.portraitStorageUri != null) 'portraitStorageUri': heroine.portraitStorageUri,
      'createdAt': heroine.createdAt ?? DateTime.now(),
      'updatedAt': DateTime.now(),
    };
  }

  static Heroine fromMap(String id, Map<String, dynamic> data) {
    return Heroine(
      id: id,
      lifeArea: _enumByValue(LifeArea.values, data['lifeArea'] as String?),
      currentState: _enumByValue(CurrentState.values, data['currentState'] as String?),
      desiredStrength: _enumByValue(DesiredStrength.values, data['desiredStrength'] as String?),
      archetype: _enumByValue(Archetype.values, data['archetype'] as String?),
      storyWorld: _enumByValue(StoryWorld.values, data['storyWorld'] as String?),
      heroineName: data['heroineName'] as String? ?? '',
      chapterTitle: data['chapterTitle'] as String? ?? '',
      aiProfile: data['aiProfile'] as String? ?? '',
      openingLine: data['openingLine'] as String? ?? '',
      reflectionPrompt: data['reflectionPrompt'] as String?,
      reflectionOptions: (data['reflectionOptions'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
      traits: (data['traits'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? const [],
      worldAtmosphere: data['worldAtmosphere'] as String?,
      strengthJourney: data['strengthJourney'] as String?,
      innerTension: data['innerTension'] as String?,
      isActive: data['isActive'] as bool? ?? false,
      createdAt: _parseDate(data['createdAt']),
      customizationCompletedAt: _parseDate(data['customizationCompletedAt']),
      portraitGeneratedAt: _parseDate(data['portraitGeneratedAt']),
      portraitStoragePath: data['portraitStoragePath'] as String?,
      portraitStorageUri: data['portraitStorageUri'] as String?,
    );
  }

  static T _enumByValue<T>(List<T> values, String? raw) {
    for (final value in values) {
      final dynamicValue = (value as dynamic).value;
      if (dynamicValue == raw) return value;
    }
    throw FormatException('Unknown enum value: $raw');
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
