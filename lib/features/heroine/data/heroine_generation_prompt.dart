import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/privacy/data/ai_payload_sanitizer.dart';

/// Compact user prompt for `heroine_generate`. System prompt lives on aiback (saves ~1.5k input tokens/call).
abstract final class HeroineGenerationPrompt {
  /// Pipe-delimited onboarding keys — minimal tokens, no duplicate labels.
  static String buildCompactUserPrompt(HeroineCreationInput input) {
    final safe = AiPayloadSanitizer.forHeroineGeneration(input);
    final parts = <String>[
      'gen',
      'lang=${safe.appLanguage.code}',
      if (safe.ageRange != null) 'a=${safe.ageRange!.value}',
      if (safe.narrativeVoice != null) 'v=${safe.narrativeVoice!.value}',
      if (safe.lifeArea != null) 'la=${safe.lifeArea!.value}',
      if (safe.currentState != null) 'cs=${safe.currentState!.value}',
      if (safe.archetype != null) 'ar=${safe.archetype!.value}',
      if (safe.storyWorld != null) 'sw=${safe.storyWorld!.value}',
      if (safe.desiredStrength != null) 'ds=${safe.desiredStrength!.value}',
    ];
    return parts.join('|');
  }

  /// Legacy alias kept for tests and tooling.
  static String buildUserPrompt(HeroineCreationInput input) => buildCompactUserPrompt(input);

  /// Request body for POST /v1/ai/heroine_generate — system prompt omitted (server-side).
  static Map<String, String> buildAiRequest(HeroineCreationInput input) {
    return {
      'prompt': buildCompactUserPrompt(input),
    };
  }
}
