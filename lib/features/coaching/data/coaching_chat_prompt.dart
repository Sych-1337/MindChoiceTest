import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Coaching prompts — compact to limit API token spend per message.
abstract final class CoachingChatPrompt {
  static const _maxHistoryMessages = 8;

  static String systemPrompt({
    required Heroine heroine,
    required AppLanguage language,
  }) {
    return '''MindChoices coach. Guide the user through heroine ${heroine.heroineName} as mirror — warm, literary, not clinical.
Archetype: ${heroine.archetype.title}. World: ${heroine.storyWorld.title}. Chapter: ${heroine.chapterTitle}.
Strength: ${heroine.desiredStrength.label}. Profile: ${_truncate(heroine.aiProfile, 280)}
Opening: "${heroine.openingLine}"
Reply in ${language.aiLanguageName}. If the user writes in another language, match their latest message language.
Reply 2–5 sentences. One gentle question when useful. No markdown/emojis. Do not role-play as ${heroine.heroineName}.''';
  }

  static String openingUserMessage(AppLanguage language) {
    return switch (language) {
      AppLanguage.en =>
        'The user opened Coaching Tip. Offer one warm insight connected to their heroine and ask how they want to begin today.',
      AppLanguage.ru =>
        'Пользователь открыл коучинг. Дай одно тёплое наблюдение, связанное с её героиней, и спроси, с чего она хочет начать сегодня.',
      AppLanguage.uk =>
        'Користувач відкрив коучинг. Дай одне тепле спостереження, пов’язане з її героїнею, і запитай, з чого вона хоче почати сьогодні.',
      AppLanguage.es =>
        'La usuaria abrió el coaching. Ofrece una observación cálida conectada con su heroína y pregunta cómo quiere empezar hoy.',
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

    final buffer = StringBuffer('Coach chat re ${heroine.heroineName}.\n');
    for (final message in recent) {
      final speaker = message.isUser ? 'U' : 'C';
      buffer.writeln('$speaker: ${message.content}');
    }
    buffer.writeln('U: $userMessage\nC:');
    return buffer.toString();
  }

  static String _truncate(String text, int maxChars) {
    final trimmed = text.trim();
    if (trimmed.length <= maxChars) return trimmed;
    return '${trimmed.substring(0, maxChars - 1)}…';
  }
}
