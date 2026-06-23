import 'package:mind_choices_app/features/heroine/data/heroine_ai_response_parser.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_content_assembler.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class MockHeroineAiService implements HeroineAiService {
  const MockHeroineAiService({this.artificialDelay = const Duration(milliseconds: 1400)});

  final Duration artificialDelay;

  @override
  Future<GeneratedHeroineContent> generateHeroine(HeroineCreationInput input) async {
    await Future<void>.delayed(artificialDelay);
    final creative = MockHeroineCreative.generate(input);
    return HeroineContentAssembler.assemble(input: input, ai: creative);
  }
}

/// Deterministic creative fields for offline / USE_MOCK_AI mode.
abstract final class MockHeroineCreative {
  static HeroineAiCreative generate(HeroineCreationInput input) {
    final world = input.storyWorld ?? StoryWorld.modernCity;

    final name = switch (world) {
      StoryWorld.modernCity => 'Mira',
      StoryWorld.paris => 'Elise',
      StoryWorld.snowy => 'Aurora',
      StoryWorld.mountain => 'Sage',
    };

    final chapterTitle = switch (world) {
      StoryWorld.modernCity => 'The City of New Directions',
      StoryWorld.paris => 'Lights Along the Seine',
      StoryWorld.snowy => 'The Garden of Quiet Wishes',
      StoryWorld.mountain => 'The Summit of Stillness',
    };

    final profileFlavor = switch (world) {
      StoryWorld.modernCity => 'Neon reflections on wet pavement mirror the choices she is finally ready to make.',
      StoryWorld.paris => 'Lantern light catches in her eyes — a reminder that being seen can feel like coming alive.',
      StoryWorld.snowy => 'Frosted windows frame a softer kind of bravery: honest wishes spoken aloud.',
      StoryWorld.mountain => 'Above the tree line, the air is thin and honest — there is nowhere left to hide from herself.',
    };

    return HeroineAiCreative(
      heroineName: name,
      chapterTitle: chapterTitle,
      openingLine:
          'I may not have all the answers yet, but I\'m finally ready to follow my own direction.',
      profileFlavor: profileFlavor,
    );
  }
}
