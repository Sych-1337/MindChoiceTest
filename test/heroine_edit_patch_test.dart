import 'package:flutter_test/flutter_test.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_edit_patch.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

void main() {
  test('HeroineEditPatch parses fenced json and applies changes', () {
    const heroine = Heroine(
      id: 'h1',
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      desiredStrength: DesiredStrength.clarity,
      archetype: Archetype.explorer,
      storyWorld: StoryWorld.modernCity,
      heroineName: 'Mira',
      chapterTitle: 'Old chapter',
      aiProfile: 'Old profile',
      openingLine: 'Old line',
      traits: ['Brave'],
    );

    const message = '''
Here is a softer version for you.

```json
{"heroineName":"Elara","traits":["Brave","Dream-led"],"archetype":"dreamer"}
```
''';

    final patch = HeroineEditPatch.tryParse(message);
    expect(patch, isNotNull);
    final updated = patch!.apply(heroine);
    expect(updated.heroineName, 'Elara');
    expect(updated.archetype, Archetype.dreamer);
    expect(updated.traits, ['Brave', 'Dream-led']);
    expect(HeroineEditPatch.stripFromDisplay(message), contains('softer version'));
  });

  test('HeroineEditPatch replaces profile with full rewrite', () {
    const heroine = Heroine(
      id: 'h1',
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      desiredStrength: DesiredStrength.clarity,
      archetype: Archetype.queen,
      storyWorld: StoryWorld.paris,
      heroineName: 'Elena',
      chapterTitle: 'Chapter',
      aiProfile: 'Elena moves through Paris with regal composure and quiet strength.',
      openingLine: 'Line',
    );

    const rewritten =
        'Elena moves through Paris with regal composure. Snow-white hair frames her face, and blue eyes hold steady clarity.';

    final updated = const HeroineEditPatch(
      aiProfile: rewritten,
      traits: ['White hair'],
    ).apply(heroine);

    expect(updated.aiProfile, rewritten);
    expect(updated.aiProfile, isNot(contains('\n\nElena with white hair')));
    expect(updated.traits, containsAll(['White hair']));
  });

  test('HeroineEditPatch merges traits without dropping existing ones', () {
    const heroine = Heroine(
      id: 'h1',
      lifeArea: LifeArea.career,
      currentState: CurrentState.careerReady,
      desiredStrength: DesiredStrength.clarity,
      archetype: Archetype.queen,
      storyWorld: StoryWorld.paris,
      heroineName: 'Elena',
      chapterTitle: 'Chapter',
      aiProfile: 'Profile',
      openingLine: 'Line',
      traits: ['Regal composure', 'Growing self-trust'],
    );

    final updated = const HeroineEditPatch(traits: ['Blue eyes']).apply(heroine);

    expect(updated.traits, ['Regal composure', 'Growing self-trust', 'Blue eyes']);
  });
}
