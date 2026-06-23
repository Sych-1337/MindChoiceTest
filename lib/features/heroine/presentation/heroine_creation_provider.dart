import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_ai_provider.dart';
import 'package:mind_choices_app/features/heroine/domain/archetype_recommender.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:uuid/uuid.dart';

enum GenerationStatus { idle, loading, success, error }

class HeroineCreationState {
  const HeroineCreationState({
    this.input = const HeroineCreationInput(),
    this.recommendedArchetype,
    this.generatedContent,
    this.status = GenerationStatus.idle,
    this.errorMessage,
  });

  final HeroineCreationInput input;
  final Archetype? recommendedArchetype;
  final GeneratedHeroineContent? generatedContent;
  final GenerationStatus status;
  final String? errorMessage;

  HeroineCreationState copyWith({
    HeroineCreationInput? input,
    Archetype? recommendedArchetype,
    GeneratedHeroineContent? generatedContent,
    GenerationStatus? status,
    String? errorMessage,
    bool clearError = false,
    bool clearGenerated = false,
  }) {
    return HeroineCreationState(
      input: input ?? this.input,
      recommendedArchetype: recommendedArchetype ?? this.recommendedArchetype,
      generatedContent: clearGenerated ? null : (generatedContent ?? this.generatedContent),
      status: status ?? this.status,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class HeroineCreationNotifier extends StateNotifier<HeroineCreationState> {
  HeroineCreationNotifier(this._aiService) : super(const HeroineCreationState());

  final HeroineAiService _aiService;

  void updateInput(HeroineCreationInput input) {
    state = state.copyWith(input: input, clearError: true);
  }

  void applyChapterSelection(LifeArea area, CurrentState currentState) {
    final input = state.input.copyWith(lifeArea: area, currentState: currentState);
    final recommended = ArchetypeRecommender.recommend(input);
    state = state.copyWith(
      input: input.copyWith(archetype: recommended),
      recommendedArchetype: recommended,
    );
  }

  void selectArchetype(Archetype archetype) {
    state = state.copyWith(
      input: state.input.copyWith(archetype: archetype),
    );
  }

  Future<void> generate() async {
    if (state.status == GenerationStatus.loading) return;
    if (!state.input.isReadyForGeneration) {
      state = state.copyWith(
        status: GenerationStatus.error,
        errorMessage: 'heroine_input_incomplete',
      );
      return;
    }

    state = state.copyWith(status: GenerationStatus.loading, clearError: true);

    try {
      final content = await _aiService.generateHeroine(state.input);
      state = state.copyWith(
        status: GenerationStatus.success,
        generatedContent: content,
      );
    } on HeroineAiException catch (error) {
      state = state.copyWith(
        status: GenerationStatus.error,
        errorMessage: error.message,
      );
    } catch (_) {
      state = state.copyWith(
        status: GenerationStatus.error,
        errorMessage: 'heroine_generate_failed',
      );
    }
  }

  void resetGeneration() {
    state = state.copyWith(
      status: GenerationStatus.idle,
      clearGenerated: true,
      clearError: true,
    );
  }

  void resetAll() {
    state = const HeroineCreationState();
  }

  Heroine? buildHeroineFromGenerated() {
    final content = state.generatedContent;
    final input = state.input;
    if (content == null || !input.isShapeValid) return null;

    return Heroine(
      id: const Uuid().v4(),
      lifeArea: input.lifeArea!,
      currentState: input.currentState!,
      desiredStrength: input.desiredStrength!,
      archetype: input.archetype!,
      storyWorld: input.storyWorld!,
      heroineName: content.heroineName,
      chapterTitle: content.chapterTitle,
      aiProfile: content.profile,
      openingLine: content.openingLine,
      reflectionPrompt: content.reflectionPrompt,
      reflectionOptions: content.reflectionOptions,
      traits: content.traits,
      worldAtmosphere: content.worldAtmosphere,
      strengthJourney: content.strengthJourney,
      innerTension: content.innerTension,
      createdAt: DateTime.now(),
    );
  }
}

final heroineCreationProvider =
    StateNotifierProvider<HeroineCreationNotifier, HeroineCreationState>(
  (ref) => HeroineCreationNotifier(ref.watch(heroineAiServiceProvider)),
);

final activeHeroineProvider = StateProvider<Heroine?>((ref) => null);

final savedHeroinesProvider = StateProvider<List<Heroine>>((ref) => []);

final userPreferredNameProvider = StateProvider<String?>((ref) => null);
