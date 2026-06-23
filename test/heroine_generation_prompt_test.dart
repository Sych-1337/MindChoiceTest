import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_generation_prompt.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  test('HeroineGenerationPrompt builds compact pipe-delimited context', () {
    const input = HeroineCreationInput(
      preferredName: 'Kate',
      ageRange: AgeRange.midYoung,
      narrativeVoice: NarrativeVoice.theyThem,
      lifeArea: LifeArea.relationships,
      currentState: CurrentState.relClarity,
      archetype: Archetype.explorer,
      storyWorld: StoryWorld.snowy,
      desiredStrength: DesiredStrength.clarity,
      appLanguage: AppLanguage.ru,
    );

    final prompt = HeroineGenerationPrompt.buildCompactUserPrompt(input);
    expect(prompt, startsWith('gen|'));
    expect(prompt, contains('lang=ru'));
    expect(prompt, isNot(contains('n=Kate')));
    expect(prompt, isNot(contains('Kate')));
    expect(prompt, contains('la=relationships'));
    expect(prompt, contains('sw=snowy'));
    expect(HeroineGenerationPrompt.buildAiRequest(input).containsKey('systemPrompt'), isFalse);
  });
}
