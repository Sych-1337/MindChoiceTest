import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
abstract final class ArchetypeRecommender {
  static Archetype recommend(HeroineCreationInput input) {
    final area = input.lifeArea;
    final state = input.currentState;

    if (area == LifeArea.career && state == CurrentState.careerReady) {
      return Archetype.explorer;
    }
    if (area == LifeArea.career && state == CurrentState.careerPlan) {
      return Archetype.strategist;
    }
    if (area == LifeArea.confidence && state == CurrentState.confidenceBoundaries) {
      return Archetype.queen;
    }
    if (area == LifeArea.confidence && state == CurrentState.confidenceSpeak) {
      return Archetype.rebel;
    }
    if (area == LifeArea.relationships && state == CurrentState.relBoundaries) {
      return Archetype.queen;
    }
    if (area == LifeArea.personalGrowth && state == CurrentState.growthEnergy) {
      return Archetype.healer;
    }
    if (area == LifeArea.personalGrowth && state == CurrentState.growthDirection) {
      return Archetype.dreamer;
    }

    return Archetype.explorer;
  }
}
