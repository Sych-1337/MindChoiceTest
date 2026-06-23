import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/data/coaching_chat_prompt.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  test('CoachingChatPrompt includes heroine context and language', () {
    final heroine = Heroine(
      id: 'h1',
      lifeArea: LifeArea.relationships,
      currentState: CurrentState.relClarity,
      desiredStrength: DesiredStrength.clarity,
      archetype: Archetype.explorer,
      storyWorld: StoryWorld.snowy,
      heroineName: 'Aurora',
      chapterTitle: 'Quiet wishes',
      aiProfile: 'Aurora is learning clarity.',
      openingLine: 'I am ready to follow my own direction.',
    );

    final prompt = CoachingChatPrompt.systemPrompt(heroine: heroine, language: AppLanguage.ru);
    expect(prompt, contains('Aurora'));
    expect(prompt, contains('Russian'));
    expect(
      CoachingChatPrompt.buildUserPrompt(
        heroine: heroine,
        history: const [],
        userMessage: 'Я хочу проверить.',
      ),
      contains('Я хочу проверить.'),
    );
  });
}
