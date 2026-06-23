import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';

class HeroineCreationInput {
  const HeroineCreationInput({
    this.preferredName,
    this.ageRange,
    this.narrativeVoice,
    this.lifeArea,
    this.currentState,
    this.archetype,
    this.storyWorld,
    this.desiredStrength,
    this.appLanguage = AppLanguage.en,
  });

  final String? preferredName;
  final AgeRange? ageRange;
  final NarrativeVoice? narrativeVoice;
  final LifeArea? lifeArea;
  final CurrentState? currentState;
  final Archetype? archetype;
  final StoryWorld? storyWorld;
  final DesiredStrength? desiredStrength;
  final AppLanguage appLanguage;

  HeroineCreationInput copyWith({
    String? preferredName,
    AgeRange? ageRange,
    NarrativeVoice? narrativeVoice,
    LifeArea? lifeArea,
    CurrentState? currentState,
    Archetype? archetype,
    StoryWorld? storyWorld,
    DesiredStrength? desiredStrength,
    AppLanguage? appLanguage,
    bool clearPreferredName = false,
  }) {
    return HeroineCreationInput(
      preferredName: clearPreferredName ? null : (preferredName ?? this.preferredName),
      ageRange: ageRange ?? this.ageRange,
      narrativeVoice: narrativeVoice ?? this.narrativeVoice,
      lifeArea: lifeArea ?? this.lifeArea,
      currentState: currentState ?? this.currentState,
      archetype: archetype ?? this.archetype,
      storyWorld: storyWorld ?? this.storyWorld,
      desiredStrength: desiredStrength ?? this.desiredStrength,
      appLanguage: appLanguage ?? this.appLanguage,
    );
  }

  bool get isAboutYouValid => ageRange != null && narrativeVoice != null;

  bool get isChapterValid => lifeArea != null && currentState != null;

  bool get isShapeValid =>
      archetype != null && storyWorld != null && desiredStrength != null;

  bool get isReadyForGeneration => isChapterValid && isShapeValid && isAboutYouValid;
}

class GeneratedHeroineContent {
  const GeneratedHeroineContent({
    required this.heroineName,
    required this.chapterTitle,
    required this.profile,
    required this.openingLine,
    required this.reflectionPrompt,
    required this.reflectionOptions,
    this.traits = const [],
    this.worldAtmosphere,
    this.strengthJourney,
    this.innerTension,
  });

  final String heroineName;
  final String chapterTitle;
  final String profile;
  final String openingLine;
  final String reflectionPrompt;
  final List<String> reflectionOptions;
  final List<String> traits;
  final String? worldAtmosphere;
  final String? strengthJourney;
  final String? innerTension;
}

class Heroine {
  const Heroine({
    required this.id,
    required this.lifeArea,
    required this.currentState,
    required this.desiredStrength,
    required this.archetype,
    required this.storyWorld,
    required this.heroineName,
    required this.chapterTitle,
    required this.aiProfile,
    required this.openingLine,
    this.reflectionPrompt,
    this.reflectionOptions = const [],
    this.traits = const [],
    this.worldAtmosphere,
    this.strengthJourney,
    this.innerTension,
    this.isActive = true,
    this.createdAt,
    this.customizationCompletedAt,
    this.portraitGeneratedAt,
    this.portraitLocalPath,
    this.portraitStoragePath,
    this.portraitStorageUri,
  });

  final String id;
  final LifeArea lifeArea;
  final CurrentState currentState;
  final DesiredStrength desiredStrength;
  final Archetype archetype;
  final StoryWorld storyWorld;
  final String heroineName;
  final String chapterTitle;
  final String aiProfile;
  final String openingLine;
  final String? reflectionPrompt;
  final List<String> reflectionOptions;
  final List<String> traits;
  final String? worldAtmosphere;
  final String? strengthJourney;
  final String? innerTension;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? customizationCompletedAt;
  final DateTime? portraitGeneratedAt;
  final String? portraitLocalPath;
  final String? portraitStoragePath;
  final String? portraitStorageUri;

  bool get isCustomizationComplete => customizationCompletedAt != null;

  bool get canGeneratePortrait =>
      isCustomizationComplete && portraitGeneratedAt == null;

  bool get hasPortraitRecord => portraitGeneratedAt != null;

  String get artworkAsset {
    if (storyWorld == StoryWorld.modernCity) {
      return 'assets/images/heroine_mira_city.png';
    }
    return storyWorld.assetPath;
  }

  Heroine copyWith({
    LifeArea? lifeArea,
    CurrentState? currentState,
    DesiredStrength? desiredStrength,
    Archetype? archetype,
    StoryWorld? storyWorld,
    String? heroineName,
    String? chapterTitle,
    String? aiProfile,
    String? openingLine,
    String? reflectionPrompt,
    List<String>? traits,
    List<String>? reflectionOptions,
    String? worldAtmosphere,
    String? strengthJourney,
    String? innerTension,
    bool? isActive,
    DateTime? customizationCompletedAt,
    DateTime? portraitGeneratedAt,
    String? portraitLocalPath,
    String? portraitStoragePath,
    String? portraitStorageUri,
    bool clearPortraitLocalPath = false,
    bool clearPortraitStoragePath = false,
    bool clearPortraitStorageUri = false,
  }) {
    return Heroine(
      id: id,
      lifeArea: lifeArea ?? this.lifeArea,
      currentState: currentState ?? this.currentState,
      desiredStrength: desiredStrength ?? this.desiredStrength,
      archetype: archetype ?? this.archetype,
      storyWorld: storyWorld ?? this.storyWorld,
      heroineName: heroineName ?? this.heroineName,
      chapterTitle: chapterTitle ?? this.chapterTitle,
      aiProfile: aiProfile ?? this.aiProfile,
      openingLine: openingLine ?? this.openingLine,
      reflectionPrompt: reflectionPrompt ?? this.reflectionPrompt,
      reflectionOptions: reflectionOptions ?? this.reflectionOptions,
      traits: traits ?? this.traits,
      worldAtmosphere: worldAtmosphere ?? this.worldAtmosphere,
      strengthJourney: strengthJourney ?? this.strengthJourney,
      innerTension: innerTension ?? this.innerTension,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      customizationCompletedAt: customizationCompletedAt ?? this.customizationCompletedAt,
      portraitGeneratedAt: portraitGeneratedAt ?? this.portraitGeneratedAt,
      portraitLocalPath:
          clearPortraitLocalPath ? null : (portraitLocalPath ?? this.portraitLocalPath),
      portraitStoragePath: clearPortraitStoragePath
          ? null
          : (portraitStoragePath ?? this.portraitStoragePath),
      portraitStorageUri: clearPortraitStorageUri
          ? null
          : (portraitStorageUri ?? this.portraitStorageUri),
    );
  }
}
