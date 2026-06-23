import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Keeps external AI calls on a coaching-safe minimum.
abstract final class AiPayloadSanitizer {
  /// Preferred name is for greetings only and never leaves the device for AI.
  static HeroineCreationInput forHeroineGeneration(HeroineCreationInput input) {
    return input.copyWith(clearPreferredName: true);
  }

  static Map<String, Object?> heroinePortraitPayload(Heroine heroine) {
    return {
      'heroineName': heroine.heroineName,
      'archetype': heroine.archetype.value,
      'storyWorld': heroine.storyWorld.value,
      'aiProfile': heroine.aiProfile,
      'traits': heroine.traits,
      if (heroine.worldAtmosphere != null) 'worldAtmosphere': heroine.worldAtmosphere,
    };
  }
}
