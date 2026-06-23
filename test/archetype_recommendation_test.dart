import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/features/heroine/domain/archetype_recommender.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  test('Career + ready for change recommends Explorer', () {
    const input = HeroineCreationInput(
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
    );
    expect(ArchetypeRecommender.recommend(input), Archetype.explorer);
  });

  test('Confidence + stronger boundaries recommends Queen', () {
    const input = HeroineCreationInput(
      lifeArea: LifeArea.confidence,
      currentState: CurrentState.confidenceBoundaries,
    );
    expect(ArchetypeRecommender.recommend(input), Archetype.queen);
  });
}
