import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/stories/domain/story_session_models.dart';

class StoryPlayState {
  const StoryPlayState({
    this.sessionId,
    this.choiceId,
    this.reflectionAnswer,
    this.customReflection,
    this.progress = 0,
    this.currentSceneId = StoryScenes.station,
    this.isCompleted = false,
  });

  final String? sessionId;
  final String? choiceId;
  final String? reflectionAnswer;
  final String? customReflection;
  final double progress;
  final String currentSceneId;
  final bool isCompleted;

  StoryPlayState copyWith({
    String? sessionId,
    String? choiceId,
    String? reflectionAnswer,
    String? customReflection,
    double? progress,
    String? currentSceneId,
    bool? isCompleted,
  }) {
    return StoryPlayState(
      sessionId: sessionId ?? this.sessionId,
      choiceId: choiceId ?? this.choiceId,
      reflectionAnswer: reflectionAnswer ?? this.reflectionAnswer,
      customReflection: customReflection ?? this.customReflection,
      progress: progress ?? this.progress,
      currentSceneId: currentSceneId ?? this.currentSceneId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  String? get savedReflection => customReflection?.isNotEmpty == true
      ? customReflection
      : reflectionAnswer;
}

class StoryPlayNotifier extends StateNotifier<StoryPlayState> {
  StoryPlayNotifier() : super(const StoryPlayState());

  void hydrateFromSession(StorySession session) {
    state = StoryPlayState(
      sessionId: session.id,
      choiceId: session.lastChoiceId,
      reflectionAnswer: session.reflectionAnswer,
      customReflection: session.customReflection,
      progress: session.progressFraction,
      currentSceneId: session.currentSceneId,
      isCompleted: session.isCompleted,
    );
  }

  void attachSession(String sessionId) {
    state = state.copyWith(sessionId: sessionId);
  }

  void saveChoice(String choiceId, {double progress = 0.15, String nextScene = StoryScenes.cafe}) {
    state = state.copyWith(
      choiceId: choiceId,
      progress: progress,
      currentSceneId: nextScene,
    );
  }

  void saveReflection(String answer, {String? custom, double progress = 0.25}) {
    state = state.copyWith(
      reflectionAnswer: answer,
      customReflection: custom,
      progress: progress,
      currentSceneId: StoryScenes.complete,
      isCompleted: true,
    );
  }

  void reset() => state = const StoryPlayState();
}

final storyPlayProvider = StateNotifierProvider<StoryPlayNotifier, StoryPlayState>(
  (ref) => StoryPlayNotifier(),
);
