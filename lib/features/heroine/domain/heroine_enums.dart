import 'package:mind_choices_app/core/config/asset_paths.dart';

enum AgeRange {
  young('18–24', '18_24'),
  midYoung('25–34', '25_34'),
  mid('35–44', '35_44'),
  mature('45+', '45_plus'),
  preferNot('Prefer not to say', 'prefer_not');

  const AgeRange(this.label, this.value);
  final String label;
  final String value;
}

enum NarrativeVoice {
  sheHer('She / her', 'she_her'),
  theyThem('They / them', 'they_them'),
  neutral('Neutral storytelling', 'neutral');

  const NarrativeVoice(this.label, this.value);
  final String label;
  final String value;
}

enum LifeArea {
  confidence('Confidence', 'I want to believe in myself more.', 'confidence'),
  career('Career', 'I\'m ready for a new professional chapter.', 'career'),
  relationships('Relationships', 'I want more clarity and balance.', 'relationships'),
  personalGrowth('Personal Growth', 'I want to reconnect with myself.', 'personal_growth');

  const LifeArea(this.title, this.description, this.value);
  final String title;
  final String description;
  final String value;
}

enum CurrentState {
  // Career
  careerStuck('I feel stuck', LifeArea.career, 'stuck'),
  careerReady('I\'m ready for change', LifeArea.career, 'ready_for_change'),
  careerAfraid('I\'m afraid to make the wrong move', LifeArea.career, 'afraid_wrong_move'),
  careerPlan('I need a clearer plan', LifeArea.career, 'need_clearer_plan'),
  // Confidence
  confidenceDoubt('I doubt myself', LifeArea.confidence, 'doubt_myself'),
  confidenceAvoid('I avoid being seen', LifeArea.confidence, 'avoid_being_seen'),
  confidenceBoundaries('I want stronger boundaries', LifeArea.confidence, 'stronger_boundaries'),
  confidenceSpeak('I\'m ready to speak up', LifeArea.confidence, 'ready_to_speak_up'),
  // Relationships
  relClarity('I need more clarity', LifeArea.relationships, 'need_clarity'),
  relHonest('I want to communicate honestly', LifeArea.relationships, 'communicate_honestly'),
  relLose('I lose myself in others', LifeArea.relationships, 'lose_myself'),
  relBoundaries('I want healthier boundaries', LifeArea.relationships, 'healthier_boundaries'),
  // Personal growth
  growthDisconnected('I feel disconnected', LifeArea.personalGrowth, 'disconnected'),
  growthEnergy('I need more energy', LifeArea.personalGrowth, 'need_energy'),
  growthDirection('I\'m seeking a new direction', LifeArea.personalGrowth, 'seeking_direction'),
  growthSlow('I want to slow down', LifeArea.personalGrowth, 'slow_down');

  const CurrentState(this.label, this.lifeArea, this.value);
  final String label;
  final LifeArea lifeArea;
  final String value;

  static List<CurrentState> forLifeArea(LifeArea area) =>
      CurrentState.values.where((s) => s.lifeArea == area).toList();
}

enum Archetype {
  queen('The Queen', 'Leads with grace, boundaries, and inner power.', 'queen'),
  explorer('The Explorer', 'Seeks new paths, courage, and possibility.', 'explorer'),
  dreamer('The Dreamer', 'Follows imagination, intuition, and possibility.', 'dreamer'),
  strategist('The Strategist', 'Creates structure, direction, and momentum.', 'strategist'),
  healer('The Healer', 'Restores energy, gentleness, and inner balance.', 'healer'),
  rebel('The Rebel', 'Chooses freedom over other people\'s expectations.', 'rebel');

  const Archetype(this.title, this.description, this.value);
  final String title;
  final String description;
  final String value;
}

enum StoryWorld {
  paris('Paris at night', 'Confidence, mystery, visibility.', 'paris', AssetPaths.worldParis),
  snowy('Snowy fairytale', 'Reflection, dreams, new goals.', 'snowy', AssetPaths.worldSnowy),
  modernCity('Modern city', 'Career, movement, independence.', 'modern_city', AssetPaths.worldCity),
  mountain('Mountain retreat', 'Clarity, calm, restoration.', 'mountain', AssetPaths.worldMountain);

  const StoryWorld(this.title, this.theme, this.value, this.assetPath);
  final String title;
  final String theme;
  final String value;
  final String assetPath;
}

/// Archetypes shown on the shape heroine screen (matches UI mockup).
const kShapeArchetypes = [
  Archetype.queen,
  Archetype.explorer,
  Archetype.dreamer,
  Archetype.strategist,
];

/// Strength chips shown on the shape heroine screen.
const kShapeStrengths = [
  DesiredStrength.courage,
  DesiredStrength.clarity,
  DesiredStrength.selfWorth,
  DesiredStrength.freedom,
];

extension ArchetypeShapeCopy on Archetype {
  String get shapeSubtitle => switch (this) {
        Archetype.queen => 'Leads with grace and inner power.',
        Archetype.explorer => 'Seeks adventure and new horizons.',
        Archetype.dreamer => 'Follows intuition and creates magic.',
        Archetype.strategist => 'Plans wisely and makes it happen.',
        Archetype.healer => 'Restores energy, gentleness, and inner balance.',
        Archetype.rebel => 'Chooses freedom over other people\'s expectations.',
      };
}

enum DesiredStrength {
  courage('Courage', 'courage'),
  clarity('Clarity', 'clarity'),
  selfWorth('Self-worth', 'self_worth'),
  freedom('Freedom', 'freedom'),
  calm('Calm', 'calm'),
  discipline('Discipline', 'discipline');

  const DesiredStrength(this.label, this.value);
  final String label;
  final String value;
}
