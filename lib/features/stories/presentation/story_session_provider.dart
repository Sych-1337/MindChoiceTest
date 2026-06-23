import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/stories/data/story_repository.dart';
import 'package:mind_choices_app/features/stories/domain/story_session_models.dart';

final storyRepositoryProvider = Provider<StoryRepository>((ref) => StoryRepository());

final activeStorySessionProvider = FutureProvider<StorySession?>((ref) async {
  final heroine = ref.watch(activeHeroineProvider);
  if (heroine == null) return null;
  return ref.watch(storyRepositoryProvider).getLatestSession(heroine.id);
});
