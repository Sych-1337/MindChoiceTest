import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_firestore_mapper.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  test('HeroineFirestoreMapper round-trips heroine fields', () {
    final heroine = Heroine(
      id: 'heroine-1',
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      desiredStrength: DesiredStrength.courage,
      archetype: Archetype.explorer,
      storyWorld: StoryWorld.modernCity,
      heroineName: 'Mira',
      chapterTitle: 'A new direction',
      aiProfile: 'Profile text',
      openingLine: 'Hello',
      reflectionPrompt: 'What do you feel?',
      reflectionOptions: const ['Hope', 'Fear'],
      isActive: true,
      createdAt: DateTime(2026, 1, 15),
    );

    final map = HeroineFirestoreMapper.toMap(heroine, isActive: true);
    final restored = HeroineFirestoreMapper.fromMap(heroine.id, map);

    expect(restored.heroineName, heroine.heroineName);
    expect(restored.lifeArea, heroine.lifeArea);
    expect(restored.archetype, heroine.archetype);
    expect(restored.reflectionOptions, heroine.reflectionOptions);
    expect(restored.isActive, isTrue);
  });
}
