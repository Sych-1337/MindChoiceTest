import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Reflection prompt + tap options built locally — no API tokens.
abstract final class HeroineReflectionTemplates {
  static ({String prompt, List<String> options}) build({
    required HeroineCreationInput input,
    required String heroineName,
    required AppLanguage language,
  }) {
    if (language == AppLanguage.en) {
      return _buildEnglish(input: input, heroineName: heroineName);
    }
    return _buildLocalized(input: input, heroineName: heroineName, language: language);
  }

  static ({String prompt, List<String> options}) _buildEnglish({
    required HeroineCreationInput input,
    required String heroineName,
  }) {
    final area = input.lifeArea ?? LifeArea.personalGrowth;
    final strength = input.desiredStrength ?? DesiredStrength.clarity;
    final state = input.currentState;

    final prompt = switch (area) {
      LifeArea.confidence =>
        'What would help you trust yourself the way $heroineName is learning to?',
      LifeArea.career =>
        'What is one honest next step in your career that $heroineName would cheer you for?',
      LifeArea.relationships =>
        'Where do you need more clarity or honesty — the same ground $heroineName is walking?',
      LifeArea.personalGrowth =>
        'What would reconnect you to yourself, the way $heroineName is finding her way home?',
    };

    return (prompt: prompt, options: _englishOptions(area, strength, state));
  }

  static ({String prompt, List<String> options}) _buildLocalized({
    required HeroineCreationInput input,
    required String heroineName,
    required AppLanguage language,
  }) {
    final area = input.lifeArea ?? LifeArea.personalGrowth;

    final prompt = switch ((language, area)) {
      (AppLanguage.ru, LifeArea.confidence) =>
        'Что поможет вам доверять себе так же, как учится $heroineName?',
      (AppLanguage.ru, LifeArea.career) =>
        'Какой честный следующий шаг в карьере поддержала бы $heroineName?',
      (AppLanguage.ru, LifeArea.relationships) =>
        'Где вам нужно больше ясности или честности — на том же пути, что и у $heroineName?',
      (AppLanguage.ru, LifeArea.personalGrowth) =>
        'Что поможет вам снова услышать себя, как $heroineName находит свой путь домой?',
      (AppLanguage.uk, LifeArea.confidence) =>
        'Що допоможе вам довіряти собі так само, як вчиться $heroineName?',
      (AppLanguage.uk, LifeArea.career) =>
        'Який чесний наступний крок у кар’єрі підтримала б $heroineName?',
      (AppLanguage.uk, LifeArea.relationships) =>
        'Де вам потрібно більше ясності чи чесності — на тому ж шляху, що й $heroineName?',
      (AppLanguage.uk, LifeArea.personalGrowth) =>
        'Що допоможе вам знову почути себе, як $heroineName знаходить свій шлях додому?',
      (AppLanguage.es, LifeArea.confidence) =>
        '¿Qué te ayudaría a confiar en ti como $heroineName está aprendiendo?',
      (AppLanguage.es, LifeArea.career) =>
        '¿Cuál es un paso honesto en tu carrera que $heroineName celebraría?',
      (AppLanguage.es, LifeArea.relationships) =>
        '¿Dónde necesitas más claridad u honestidad — en el mismo camino que $heroineName?',
      (AppLanguage.es, LifeArea.personalGrowth) =>
        '¿Qué te reconectaría contigo misma, como $heroineName encuentra su camino a casa?',
      _ => 'What would help you begin today with $heroineName?',
    };

    final options = switch (language) {
      AppLanguage.ru => const [
          'Мне можно начать, даже если я ещё не готова.',
          'Я могу выбрать честность вместо идеальности.',
          'Мой следующий шаг может быть маленьким и настоящим.',
        ],
      AppLanguage.uk => const [
          'Мені можна почати, навіть якщо я ще не готова.',
          'Я можу обрати чесність замість ідеальності.',
          'Мій наступний крок може бути маленьким і справжнім.',
        ],
      AppLanguage.es => const [
          'Puedo empezar aunque aún no me sienta lista.',
          'Puedo elegir la honestidad por encima de la perfección.',
          'Mi próximo paso puede ser pequeño y verdadero.',
        ],
      AppLanguage.en => _englishOptions(
          area,
          input.desiredStrength ?? DesiredStrength.clarity,
          input.currentState,
        ),
    };

    return (prompt: prompt, options: options);
  }

  static List<String> _englishOptions(
    LifeArea area,
    DesiredStrength strength,
    CurrentState? state,
  ) {
    final strengthLabel = strength.label.toLowerCase();
    final areaLabel = area.title.toLowerCase();

    final first = switch (state) {
      CurrentState.careerStuck => 'I am allowed to move before the whole path is clear.',
      CurrentState.careerAfraid => 'A imperfect step still counts as courage.',
      CurrentState.confidenceDoubt => 'I can doubt and still choose myself.',
      CurrentState.confidenceAvoid => 'Being seen is risky — and still worth it.',
      CurrentState.relLose => 'I can love others without losing myself.',
      CurrentState.growthDisconnected => 'Coming back to myself can start very small.',
      _ => 'I am allowed to begin before I feel ready.',
    };

    final second = 'I can choose $strengthLabel over perfection in my $areaLabel chapter.';
    final third = switch (area) {
      LifeArea.career => 'My next professional move can be honest and sized to today.',
      LifeArea.confidence => 'My voice matters even when it shakes a little.',
      LifeArea.relationships => 'I can ask for what I need without apologising for it.',
      LifeArea.personalGrowth => 'Rest and reflection are part of growth, not delays.',
    };

    return [first, second, third];
  }
}
