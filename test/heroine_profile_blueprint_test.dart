import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_ai_response_parser.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_content_assembler.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_profile_blueprint.dart';

void main() {
  test('HeroineProfileBlueprint maps all onboarding fields', () {
    const input = HeroineCreationInput(
      preferredName: 'Kate',
      ageRange: AgeRange.mid,
      narrativeVoice: NarrativeVoice.sheHer,
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      archetype: Archetype.strategist,
      storyWorld: StoryWorld.modernCity,
      desiredStrength: DesiredStrength.discipline,
      appLanguage: AppLanguage.en,
    );

    final blueprint = HeroineProfileBlueprint.fromInput(input);
    expect(blueprint.lifeChapter, contains('career'));
    expect(blueprint.innerTension, isNotEmpty);
    expect(blueprint.archetypeEssence, contains('structure'));
    expect(blueprint.worldAtmosphere, contains('Glass towers'));
    expect(blueprint.mirrorNote, contains('Kate'));
    expect(blueprint.traits, hasLength(3));

    const creative = HeroineAiCreative(
      heroineName: 'Mira',
      chapterTitle: 'City Momentum',
      openingLine: 'I am ready.',
      profileFlavor: 'Neon on wet pavement.',
    );

    final content = HeroineContentAssembler.assemble(input: input, ai: creative);
    expect(content.profile.length, greaterThan(200));
    expect(content.strengthJourney, contains('discipline'));
  });
}
