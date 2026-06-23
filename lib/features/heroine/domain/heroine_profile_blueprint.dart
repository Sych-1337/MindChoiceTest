import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Rich narrative scaffolding built locally from onboarding enums — no API tokens.
class HeroineProfileBlueprint {
  const HeroineProfileBlueprint({
    required this.lifeChapter,
    required this.innerTension,
    required this.archetypeEssence,
    required this.worldAtmosphere,
    required this.strengthQuest,
    required this.ageTexture,
    required this.mirrorNote,
    required this.traits,
    required this.voice,
  });

  final String lifeChapter;
  final String innerTension;
  final String archetypeEssence;
  final String worldAtmosphere;
  final String strengthQuest;
  final String ageTexture;
  final String mirrorNote;
  final List<String> traits;
  final NarrativeVoiceGuide voice;

  static HeroineProfileBlueprint fromInput(HeroineCreationInput input) {
    final area = input.lifeArea ?? LifeArea.personalGrowth;
    final state = input.currentState ?? CurrentState.growthDirection;
    final archetype = input.archetype ?? Archetype.explorer;
    final world = input.storyWorld ?? StoryWorld.modernCity;
    final strength = input.desiredStrength ?? DesiredStrength.clarity;
    final voice = NarrativeVoiceGuide.from(input.narrativeVoice);

    return HeroineProfileBlueprint(
      lifeChapter: _lifeChapter(area, state),
      innerTension: _innerTension(state),
      archetypeEssence: _archetypeEssence(archetype, strength),
      worldAtmosphere: _worldAtmosphere(world, area),
      strengthQuest: _strengthQuest(strength, area),
      ageTexture: _ageTexture(input.ageRange),
      mirrorNote: _mirrorNote(input.preferredName, voice),
      traits: _traits(archetype, strength, state, input.appLanguage),
      voice: voice,
    );
  }
}

class NarrativeVoiceGuide {
  const NarrativeVoiceGuide({
    required this.subject,
    required this.object,
    required this.possessive,
    required this.reflexive,
  });

  final String subject;
  final String object;
  final String possessive;
  final String reflexive;

  static NarrativeVoiceGuide from(NarrativeVoice? voice) {
    return switch (voice) {
      NarrativeVoice.sheHer => const NarrativeVoiceGuide(
          subject: 'She',
          object: 'her',
          possessive: 'her',
          reflexive: 'herself',
        ),
      NarrativeVoice.theyThem => const NarrativeVoiceGuide(
          subject: 'They',
          object: 'them',
          possessive: 'their',
          reflexive: 'themselves',
        ),
      NarrativeVoice.neutral => const NarrativeVoiceGuide(
          subject: 'The heroine',
          object: 'her',
          possessive: 'her',
          reflexive: 'herself',
        ),
      null => const NarrativeVoiceGuide(
          subject: 'She',
          object: 'her',
          possessive: 'her',
          reflexive: 'herself',
        ),
    };
  }
}

String _lifeChapter(LifeArea area, CurrentState state) {
  final areaLine = switch (area) {
    LifeArea.confidence => 'confidence and self-belief',
    LifeArea.career => 'career and professional direction',
    LifeArea.relationships => 'relationships and emotional honesty',
    LifeArea.personalGrowth => 'personal growth and inner reconnection',
  };
  return 'This chapter centres on $areaLine — ${state.label.toLowerCase()}.';
}

String _innerTension(CurrentState state) {
  return switch (state) {
    CurrentState.careerStuck =>
      'The weight of standing still meets a quiet refusal to stay small forever.',
    CurrentState.careerReady =>
      'Change is no longer a distant idea — it is knocking at the door.',
    CurrentState.careerAfraid =>
      'Every option feels loaded, yet inaction has its own cost.',
    CurrentState.careerPlan =>
      'Ambition is present; what is missing is a map she can trust.',
    CurrentState.confidenceDoubt =>
      'Self-doubt speaks loudly, but a steadier voice is learning to answer back.',
    CurrentState.confidenceAvoid =>
      'Visibility feels risky, yet hiding has started to feel heavier than showing up.',
    CurrentState.confidenceBoundaries =>
      'She is tired of bending — and ready to stand in her own shape.',
    CurrentState.confidenceSpeak =>
      'Words have been held back too long; honesty is becoming non-negotiable.',
    CurrentState.relClarity =>
      'Mixed signals and half-truths are giving way to a need for plain sight.',
    CurrentState.relHonest =>
      'Connection matters, but only if it can hold the truth.',
    CurrentState.relLose =>
      'She is learning where she ends and someone else begins.',
    CurrentState.relBoundaries =>
      'Love without limits has left her drained — healthier lines are forming.',
    CurrentState.growthDisconnected =>
      'A sense of drift asks her to come home to herself again.',
    CurrentState.growthEnergy =>
      'Exhaustion is a signal, not a sentence — restoration is part of the path.',
    CurrentState.growthDirection =>
      'The old map no longer fits; a new horizon is calling.',
    CurrentState.growthSlow =>
      'Speed was never the answer — presence might be.',
  };
}

String _archetypeEssence(Archetype archetype, DesiredStrength strength) {
  final base = switch (archetype) {
    Archetype.queen =>
      'She leads with grace and clear boundaries, carrying authority without hardness.',
    Archetype.explorer =>
      'She moves toward the unknown with curiosity, trusting that the path reveals itself step by step.',
    Archetype.dreamer =>
      'She listens to intuition and imagination, turning inner images into brave outward choices.',
    Archetype.strategist =>
      'She builds structure from chaos, turning intention into steady, workable momentum.',
    Archetype.healer =>
      'She tends to what is tender inside, restoring energy through gentleness rather than force.',
    Archetype.rebel =>
      'She chooses authenticity over approval, rewriting rules that never truly fit.',
  };
  final strengthHint = switch (strength) {
    DesiredStrength.courage => 'Courage is her compass, not her costume.',
    DesiredStrength.clarity => 'Clarity is what she is learning to trust more than noise.',
    DesiredStrength.selfWorth => 'Self-worth is becoming something she practices, not performs.',
    DesiredStrength.freedom => 'Freedom means choosing herself, even when it disappoints others.',
    DesiredStrength.calm => 'Calm is not passivity — it is power held quietly.',
    DesiredStrength.discipline => 'Discipline is how she honours what she says matters.',
  };
  return '$base $strengthHint';
}

String _worldAtmosphere(StoryWorld world, LifeArea area) {
  final setting = switch (world) {
    StoryWorld.paris =>
      'Her story unfolds under Parisian lights — cobblestones, velvet shadows, and the courage to be seen.',
    StoryWorld.snowy =>
      'Snow quiets the world around her; in that stillness, wishes and honest goals take shape.',
    StoryWorld.modernCity =>
      'Glass towers and late trains mirror her hunger for movement, independence, and a career that feels alive.',
    StoryWorld.mountain =>
      'Thin mountain air strips away distraction; up here, clarity and restoration feel possible again.',
  };
  final theme = switch (world) {
    StoryWorld.paris => world.theme,
    StoryWorld.snowy => world.theme,
    StoryWorld.modernCity => world.theme,
    StoryWorld.mountain => world.theme,
  };
  return '$setting The world whispers of $theme — a backdrop for ${area.title.toLowerCase()}.';
}

String _strengthQuest(DesiredStrength strength, LifeArea area) {
  return switch (strength) {
    DesiredStrength.courage =>
      'She is learning that ${strength.label.toLowerCase()} in ${area.title.toLowerCase()} does not mean fearless — it means willing.',
    DesiredStrength.clarity =>
      'She is practising ${strength.label.toLowerCase()} so her next step in ${area.title.toLowerCase()} can be honest and chosen.',
    DesiredStrength.selfWorth =>
      'She is reclaiming ${strength.label.toLowerCase()} — not as a trophy, but as a daily way of treating herself.',
    DesiredStrength.freedom =>
      'She is reaching for ${strength.label.toLowerCase()} — room to choose, change, and breathe on her own terms.',
    DesiredStrength.calm =>
      'She is cultivating ${strength.label.toLowerCase()} so reactivity no longer writes her story.',
    DesiredStrength.discipline =>
      'She is building ${strength.label.toLowerCase()} — small, steady acts that honour what she says she wants.',
  };
}

String _ageTexture(AgeRange? age) {
  return switch (age) {
    AgeRange.young => 'She stands at the threshold of a vivid new chapter, full of firsts and possibility.',
    AgeRange.midYoung => 'She is building momentum — old patterns loosening as new convictions take hold.',
    AgeRange.mid => 'She brings lived experience and renewed courage to choices that once felt too late.',
    AgeRange.mature => 'She carries depth and wisdom, with still plenty of room to grow into who she is becoming.',
    AgeRange.preferNot => 'She is in a season of meaningful change that does not need a number to be real.',
    null => 'She is in a season of meaningful change.',
  };
}

String _mirrorNote(String? preferredName, NarrativeVoiceGuide voice) {
  if (preferredName == null || preferredName.trim().isEmpty) {
    return 'Like you, she is not trying to be perfect — only more true.';
  }
  final name = preferredName.trim();
  return 'In quiet moments, she mirrors someone like $name — not as a copy, but as a symbolic companion on the same road.';
}

List<String> _traits(
  Archetype archetype,
  DesiredStrength strength,
  CurrentState state,
  AppLanguage language,
) {
  final strings = AppStrings(language);
  return strings.heroineTraits(
    archetype: archetype,
    strength: strength,
    area: state.lifeArea,
  );
}
