import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_ai_response_parser.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_content_assembler.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  group('HeroineAiResponseParser', () {
    test('parseCreative reads slim JSON', () {
      const raw = '''
{
  "heroineName": "Aurora",
  "chapterTitle": "Snowlit Honesty",
  "openingLine": "I am ready to speak what I have been hiding.",
  "profileFlavor": "Frosted glass and candlelight frame her bravest wishes."
}
''';

      final creative = HeroineAiResponseParser.parseCreative(raw);
      expect(creative.heroineName, 'Aurora');
      expect(creative.profileFlavor, contains('Frosted'));
    });

    test('assembler builds rich profile from blueprint + creative', () {
      const input = HeroineCreationInput(
        preferredName: 'Kate',
        ageRange: AgeRange.midYoung,
        narrativeVoice: NarrativeVoice.theyThem,
        lifeArea: LifeArea.relationships,
        currentState: CurrentState.relClarity,
        archetype: Archetype.explorer,
        storyWorld: StoryWorld.snowy,
        desiredStrength: DesiredStrength.clarity,
        appLanguage: AppLanguage.en,
      );

      const creative = HeroineAiCreative(
        heroineName: 'Aurora',
        chapterTitle: 'Snowlit Honesty',
        openingLine: 'I am ready to speak what I have been hiding.',
        profileFlavor: 'Frosted glass and candlelight frame her braveest wishes.',
      );

      final content = HeroineContentAssembler.assemble(input: input, ai: creative);
      expect(content.profile, contains('Aurora'));
      expect(content.profile, contains('relationships'));
      expect(content.profile, contains('Frosted glass'));
      expect(content.traits, hasLength(3));
      expect(content.reflectionOptions, hasLength(3));
      expect(content.reflectionPrompt, contains('Aurora'));
    });
  });
}
