import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Asks the model to turn a customization chat into a save-ready json patch.
abstract final class HeroineEditRewritePrompt {
  static String systemPrompt({
    required Heroine heroine,
    required AppLanguage language,
  }) {
    return '''MindChoices heroine rewrite engine. Convert the customization conversation into a json patch.
Reply in ${language.aiLanguageName}. Output valid json only inside a fenced block.

Current heroine baseline:
- name: ${heroine.heroineName}
- chapter: ${heroine.chapterTitle}
- archetype: ${heroine.archetype.value}
- world: ${heroine.storyWorld.value}
- strength: ${heroine.desiredStrength.value}
- traits: ${heroine.traits.join(', ')}
- profile: ${heroine.aiProfile}
- opening: "${heroine.openingLine}"

Rules:
- Include ONLY fields that should change based on the conversation.
- aiProfile must be the COMPLETE rewritten profile (4–6 short paragraphs). Start from the current profile, preserve coaching themes and personality, and integrate every requested change into the prose — never append a sentence at the end.
- traits must list only new or changed traits; existing traits are preserved automatically.
- Keep literary tone throughout the rewritten profile.
- Optional keys: heroineName, chapterTitle, aiProfile, openingLine, traits, worldAtmosphere, strengthJourney, innerTension, archetype, storyWorld, desiredStrength.

```json
{"aiProfile":"...","traits":["..."]}
```''';
  }

  static String buildFinalizeUserPrompt({
    required Heroine heroine,
    required List<CoachingMessage> messages,
  }) {
    final buffer = StringBuffer(
      'Finalize customization for ${heroine.heroineName}. '
      'Return the json patch for all changes the user requested in this chat.\n\n',
    );
    for (final message in messages) {
      final speaker = message.isUser ? 'User' : 'Coach';
      buffer.writeln('$speaker: ${message.content}');
    }
    buffer.writeln('\nCoach json patch:');
    return buffer.toString();
  }
}
