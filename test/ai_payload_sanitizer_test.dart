import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/privacy/data/ai_payload_sanitizer.dart';

void main() {
  test('AiPayloadSanitizer removes preferred name from heroine generation payload', () {
    const input = HeroineCreationInput(
      preferredName: 'Anna',
      ageRange: AgeRange.midYoung,
      narrativeVoice: NarrativeVoice.sheHer,
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      archetype: Archetype.strategist,
      storyWorld: StoryWorld.modernCity,
      desiredStrength: DesiredStrength.clarity,
      appLanguage: AppLanguage.en,
    );

    final safe = AiPayloadSanitizer.forHeroineGeneration(input);
    expect(safe.preferredName, isNull);
    expect(safe.ageRange, AgeRange.midYoung);
  });
}
