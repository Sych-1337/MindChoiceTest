import 'dart:convert';

import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class MockCoachingChatService implements CoachingChatService {
  const MockCoachingChatService({this.artificialDelay = const Duration(milliseconds: 900)});

  final Duration artificialDelay;

  @override
  Future<String> generateReply({
    required Heroine heroine,
    required List<CoachingMessage> history,
    required String userMessage,
    required AppLanguage language,
    CoachingChatKind kind = CoachingChatKind.coaching,
  }) async {
    await Future<void>.delayed(artificialDelay);

    if (kind.isHeroineEdit) {
      return _editReply(heroine: heroine, history: history, userMessage: userMessage, language: language);
    }

    if (history.isEmpty) {
      return switch (language) {
        AppLanguage.ru =>
          '${heroine.heroineName} входит в главу «${heroine.chapterTitle}», учась ${heroine.desiredStrength.label.toLowerCase()}. '
              'С чего вам сегодня хочется начать — с маленького шага или с честного разговора?',
        AppLanguage.uk =>
          '${heroine.heroineName} входить у розділ «${heroine.chapterTitle}», вчачись ${heroine.desiredStrength.label.toLowerCase()}. '
              'З чого вам сьогодні хочеться почати — з маленького кроку чи з чесної розмови?',
        AppLanguage.es =>
          '${heroine.heroineName} entra en el capítulo «${heroine.chapterTitle}», aprendiendo ${heroine.desiredStrength.label.toLowerCase()}. '
              '¿Por dónde te gustaría empezar hoy: un paso pequeño o una conversación honesta?',
        AppLanguage.en =>
          '${heroine.heroineName} is walking into ${heroine.storyWorld.title.toLowerCase()} '
              'while learning ${heroine.desiredStrength.label.toLowerCase()}. '
              'What feels most honest for you to try today — one small step, or one honest conversation?',
      };
    }

    return switch (language) {
      AppLanguage.ru =>
        'Если бы ${heroine.heroineName} выбирала с ${heroine.desiredStrength.label.toLowerCase()} прямо сейчас, '
            'она начала бы с меньшего, чем позволяет гордость. Как бы выглядел «маленький и честный» шаг для вас на этой неделе?',
      AppLanguage.uk =>
        'Якби ${heroine.heroineName} обирала з ${heroine.desiredStrength.label.toLowerCase()} просто зараз, '
            'вона почала б із меншого, ніж дозволяє гордість. Як виглядав би «маленький і чесний» крок для вас цього тижня?',
      AppLanguage.es =>
        'Si ${heroine.heroineName} eligiera con ${heroine.desiredStrength.label.toLowerCase()} ahora mismo, '
            'empezaría más pequeño de lo que el orgullo permite. ¿Cómo sería un paso «pequeño y honesto» para ti esta semana?',
      AppLanguage.en =>
        'If ${heroine.heroineName} were choosing with ${heroine.desiredStrength.label.toLowerCase()} right now, '
            'she would start smaller than pride allows. What would "small and honest" look like for you this week?',
    };
  }

  String _editReply({
    required Heroine heroine,
    required List<CoachingMessage> history,
    required String userMessage,
    required AppLanguage language,
  }) {
    if (history.isEmpty) {
      return switch (language) {
        AppLanguage.ru =>
          'Давайте настроим ${heroine.heroineName} под вас. Что вы хотите добавить, изменить или убрать — в характере, настроении, внешнем образе или в истории?',
        AppLanguage.uk =>
          'Давайте налаштуємо ${heroine.heroineName} під вас. Що ви хочете додати, змінити або прибрати — у характері, настрої, образі чи в історії?',
        AppLanguage.es =>
          'Afinemos a ${heroine.heroineName} contigo. ¿Qué quieres añadir, cambiar o quitar — en personalidad, ambiente, apariencia o historia?',
        AppLanguage.en =>
          'Let\'s shape ${heroine.heroineName} with you. What would you like to add, change, or remove — in personality, mood, appearance, or story details?',
      };
    }

    final lower = userMessage.toLowerCase();
    if (lower.contains('name') || lower.contains('имя') || lower.contains('ім') || lower.contains('nombre')) {
      final patch = jsonEncode({'heroineName': '${heroine.heroineName} Nova'});
      return switch (language) {
        AppLanguage.ru => 'Можем сделать имя чуть более мечтательным. Вот предложение для сохранения:\n\n```json\n$patch\n```',
        AppLanguage.uk => 'Можемо зробити ім’я трохи мрійливішим. Ось пропозиція для збереження:\n\n```json\n$patch\n```',
        AppLanguage.es => 'Podemos hacer el nombre un poco más soñador. Aquí va una propuesta para guardar:\n\n```json\n$patch\n```',
        AppLanguage.en => 'We can make the name feel a little more dream-led. Here is a save-ready suggestion:\n\n```json\n$patch\n```',
      };
    }

    return switch (language) {
      AppLanguage.ru =>
        'Поняла. Расскажите подробнее — что именно должно измениться в ${heroine.heroineName}: тон, черты, внешний образ или первая реплика?',
      AppLanguage.uk =>
        'Зрозуміла. Розкажіть детальніше — що саме має змінитися в ${heroine.heroineName}: тон, риси, образ чи перша репліка?',
      AppLanguage.es =>
        'Entiendo. Cuéntame más — ¿qué debería cambiar en ${heroine.heroineName}: tono, rasgos, apariencia o primera línea?',
      AppLanguage.en =>
        'I hear you. Tell me more — what should shift in ${heroine.heroineName}: tone, traits, appearance mood, or opening line?',
    };
  }
}
