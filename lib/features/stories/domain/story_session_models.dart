import 'package:cloud_firestore/cloud_firestore.dart';

abstract final class StoryIds {
  static const cityOfNewDirections = 'city_of_new_directions';
}

abstract final class StoryScenes {
  static const station = 'station';
  static const cafe = 'cafe';
  static const complete = 'complete';
}

enum StorySessionStatus { inProgress, completed }

class StorySession {
  const StorySession({
    required this.id,
    required this.heroineId,
    required this.storyId,
    required this.currentChapter,
    required this.currentSceneId,
    required this.progressPercent,
    required this.status,
    this.lastChoiceId,
    this.reflectionAnswer,
    this.customReflection,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String heroineId;
  final String storyId;
  final int currentChapter;
  final String currentSceneId;
  final int progressPercent;
  final StorySessionStatus status;
  final String? lastChoiceId;
  final String? reflectionAnswer;
  final String? customReflection;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  double get progressFraction => progressPercent / 100;

  String? get savedReflection =>
      customReflection?.isNotEmpty == true ? customReflection : reflectionAnswer;

  bool get isCompleted => status == StorySessionStatus.completed;

  StorySession copyWith({
    int? currentChapter,
    String? currentSceneId,
    int? progressPercent,
    StorySessionStatus? status,
    String? lastChoiceId,
    String? reflectionAnswer,
    String? customReflection,
  }) {
    return StorySession(
      id: id,
      heroineId: heroineId,
      storyId: storyId,
      currentChapter: currentChapter ?? this.currentChapter,
      currentSceneId: currentSceneId ?? this.currentSceneId,
      progressPercent: progressPercent ?? this.progressPercent,
      status: status ?? this.status,
      lastChoiceId: lastChoiceId ?? this.lastChoiceId,
      reflectionAnswer: reflectionAnswer ?? this.reflectionAnswer,
      customReflection: customReflection ?? this.customReflection,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      'heroineId': heroineId,
      'storyId': storyId,
      'currentChapter': currentChapter,
      'currentSceneId': currentSceneId,
      'progressPercent': progressPercent,
      'status': status.name,
      if (lastChoiceId != null) 'lastChoiceId': lastChoiceId,
      if (reflectionAnswer != null) 'reflectionAnswer': reflectionAnswer,
      if (customReflection != null) 'customReflection': customReflection,
      'updatedAt': DateTime.now(),
    };
  }

  factory StorySession.fromMap(String id, Map<String, dynamic> data) {
    return StorySession(
      id: id,
      heroineId: data['heroineId'] as String? ?? '',
      storyId: data['storyId'] as String? ?? StoryIds.cityOfNewDirections,
      currentChapter: data['currentChapter'] as int? ?? 1,
      currentSceneId: data['currentSceneId'] as String? ?? StoryScenes.station,
      progressPercent: data['progressPercent'] as int? ?? 0,
      status: _parseStatus(data['status'] as String?),
      lastChoiceId: data['lastChoiceId'] as String?,
      reflectionAnswer: data['reflectionAnswer'] as String?,
      customReflection: data['customReflection'] as String?,
      createdAt: _parseDate(data['createdAt']),
      updatedAt: _parseDate(data['updatedAt']),
    );
  }

  static StorySessionStatus _parseStatus(String? raw) {
    if (raw == StorySessionStatus.completed.name) return StorySessionStatus.completed;
    return StorySessionStatus.inProgress;
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}
