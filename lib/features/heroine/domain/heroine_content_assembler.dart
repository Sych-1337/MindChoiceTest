import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_ai_response_parser.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_profile_blueprint.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_reflection_templates.dart';

/// Merges local blueprint + AI creative + local reflections into a full heroine.
abstract final class HeroineContentAssembler {
  static GeneratedHeroineContent assemble({
    required HeroineCreationInput input,
    required HeroineAiCreative ai,
  }) {
    final blueprint = HeroineProfileBlueprint.fromInput(input);
    final voice = blueprint.voice;
    final reflections = HeroineReflectionTemplates.build(
      input: input,
      heroineName: ai.heroineName,
      language: input.appLanguage,
    );

    final profile = input.appLanguage == AppLanguage.en
        ? _composeProfile(
            heroineName: ai.heroineName,
            blueprint: blueprint,
            profileFlavor: ai.profileFlavor,
            voice: voice,
          )
        : _composeLocalizedProfile(
            heroineName: ai.heroineName,
            voice: voice,
            profileFlavor: ai.profileFlavor,
          );

    return GeneratedHeroineContent(
      heroineName: ai.heroineName,
      chapterTitle: ai.chapterTitle,
      profile: profile,
      openingLine: ai.openingLine,
      reflectionPrompt: reflections.prompt,
      reflectionOptions: reflections.options,
      traits: blueprint.traits,
      worldAtmosphere: blueprint.worldAtmosphere,
      strengthJourney: blueprint.strengthQuest,
      innerTension: blueprint.innerTension,
    );
  }

  static String _composeProfile({
    required String heroineName,
    required HeroineProfileBlueprint blueprint,
    required String profileFlavor,
    required NarrativeVoiceGuide voice,
  }) {
    final flavor = profileFlavor.trim();
    final paragraphs = <String>[
      '${voice.subject} is $heroineName. ${blueprint.lifeChapter} ${blueprint.innerTension}',
      blueprint.archetypeEssence,
      blueprint.worldAtmosphere,
      '${blueprint.strengthQuest} ${blueprint.ageTexture}',
      if (blueprint.mirrorNote.isNotEmpty) blueprint.mirrorNote,
      if (flavor.isNotEmpty) flavor,
    ];
    return paragraphs.where((p) => p.trim().isNotEmpty).join('\n\n');
  }

  static String _composeLocalizedProfile({
    required String heroineName,
    required NarrativeVoiceGuide voice,
    required String profileFlavor,
  }) {
    final flavor = profileFlavor.trim();
    if (flavor.isEmpty) {
      return '${voice.subject} — $heroineName.';
    }

    final intro = '${voice.subject} — $heroineName.';
    final flavorParagraphs = flavor
      .split(RegExp(r'\n{2,}'))
      .map((part) => part.trim())
      .where((part) => part.isNotEmpty)
      .toList();

    if (flavorParagraphs.length <= 1 && !flavor.contains('\n')) {
      return '$intro\n\n$flavor';
    }

    return [intro, ...flavorParagraphs].join('\n\n');
  }
}
