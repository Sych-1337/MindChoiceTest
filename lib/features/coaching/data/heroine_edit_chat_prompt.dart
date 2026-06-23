import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Prompts for AI-guided heroine customization chat.
abstract final class HeroineEditChatPrompt {
  static const _maxHistoryMessages = 8;

  static String systemPrompt({
    required Heroine heroine,
    required AppLanguage language,
  }) {
    return '''MindChoices heroine customizer. Help the user refine their story heroine through conversation.
Reply in ${language.aiLanguageName}. If the user writes in another language, match their latest message.

Current heroine:
- name: ${heroine.heroineName}
- chapter: ${heroine.chapterTitle}
- archetype: ${heroine.archetype.value}
- world: ${heroine.storyWorld.value}
- strength: ${heroine.desiredStrength.value}
- traits: ${heroine.traits.join(', ')}
- profile: ${heroine.aiProfile}
- opening: "${heroine.openingLine}"

Flow:
1. Ask what they want to add, change, or remove (personality, appearance, hair, eyes, clothing mood, voice, traits, chapter title, opening line, profile, archetype feel, world mood).
2. Mirror their wishes in warm literary language and clarify when needed.
3. When the user states concrete appearance or personality changes, include a json patch in the SAME reply:

```json
{"aiProfile":"...","traits":["..."]}
```

4. When the user asks to save or confirms changes, ALWAYS include the json patch.

Patch keys (optional): heroineName, chapterTitle, aiProfile, openingLine, traits (array), worldAtmosphere, strengthJourney, innerTension, archetype (queen|explorer|dreamer|strategist|healer|rebel), storyWorld (paris|snowy|modern_city|mountain), desiredStrength (courage|clarity|self_worth|freedom|calm|discipline).

Rules:
- 2–5 sentences of conversation.
- aiProfile must be the FULL rewritten profile (4–6 short paragraphs), not a fragment. Keep the heroine's core story, coaching themes, and existing traits, and weave in every new detail naturally — never tack facts onto the end.
- traits: list only new or updated traits; existing traits are merged automatically.
- Include the json block whenever changes are concrete. No emojis.''';
  }

  static String openingUserMessage(AppLanguage language) {
    return switch (language) {
      AppLanguage.en =>
        'The user opened heroine customization. Greet warmly and ask what they want to add, change, or remove about their heroine.',
      AppLanguage.ru =>
        'Пользователь открыл кастомизацию героини. Тепло поприветствуй и спроси, что она хочет добавить, изменить или убрать в героине.',
      AppLanguage.uk =>
        'Користувач відкрив кастомізацію героїні. Тепло привітай і запитай, що вона хоче додати, змінити або прибрати в героїні.',
      AppLanguage.es =>
        'La usuaria abrió la personalización de la heroína. Saluda con calidez y pregunta qué quiere añadir, cambiar o quitar de su heroína.',
    };
  }

  static String buildUserPrompt({
    required Heroine heroine,
    required List<CoachingMessage> history,
    required String userMessage,
  }) {
    final recent = history.length <= _maxHistoryMessages
        ? history
        : history.sublist(history.length - _maxHistoryMessages);

    final buffer = StringBuffer('Customize ${heroine.heroineName}.\n');
    for (final message in recent) {
      final speaker = message.isUser ? 'U' : 'A';
      buffer.writeln('$speaker: ${message.content}');
    }
    buffer.writeln('U: $userMessage\nA:');
    return buffer.toString();
  }
}
