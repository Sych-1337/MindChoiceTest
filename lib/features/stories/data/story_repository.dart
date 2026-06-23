import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';
import 'package:mind_choices_app/features/stories/domain/story_session_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class StoryRepository {
  StoryRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    SharedPreferences? prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _prefs = prefs;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final SharedPreferences? _prefs;

  static const _localKey = 'mindchoices_story_sessions';

  String? get _authUid => _auth.currentUser?.uid;
  bool get _useCloud => _authUid != null;

  Future<StorySession?> getLatestSession(String heroineId, {String? storyId}) async {
    final targetStory = storyId ?? StoryIds.cityOfNewDirections;
    if (_useCloud) {
      final snap = await FirestorePaths.userStorySessions(_authUid!)
          .where('heroineId', isEqualTo: heroineId)
          .where('storyId', isEqualTo: targetStory)
          .orderBy('updatedAt', descending: true)
          .limit(1)
          .get();
      if (snap.docs.isEmpty) return null;
      final doc = snap.docs.first;
      return StorySession.fromMap(doc.id, doc.data());
    }

    final local = await _loadLocal();
    return local
        .where((s) => s.heroineId == heroineId && s.storyId == targetStory)
        .fold<StorySession?>(null, (latest, session) {
      if (latest == null) return session;
      final a = session.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      final b = latest.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
      return a.isAfter(b) ? session : latest;
    });
  }

  Future<StorySession> getOrCreateSession({
    required String heroineId,
    String storyId = StoryIds.cityOfNewDirections,
  }) async {
    final existing = await getLatestSession(heroineId, storyId: storyId);
    if (existing != null && !existing.isCompleted) return existing;

    final id = const Uuid().v4();
    final session = StorySession(
      id: id,
      heroineId: heroineId,
      storyId: storyId,
      currentChapter: 1,
      currentSceneId: StoryScenes.station,
      progressPercent: 0,
      status: StorySessionStatus.inProgress,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    if (_useCloud) {
      await FirestorePaths.userStorySessions(_authUid!).doc(id).set({
        ...session.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _upsertLocal(session);
    }
    return session;
  }

  Future<StorySession> saveChoice({
    required StorySession session,
    required String sceneId,
    required String choiceId,
    required int progressPercent,
    required String nextSceneId,
  }) async {
    final updated = session.copyWith(
      lastChoiceId: choiceId,
      currentSceneId: nextSceneId,
      progressPercent: progressPercent,
    );

    if (_useCloud) {
      final batch = _firestore.batch();
      final sessionRef = FirestorePaths.userStorySessions(_authUid!).doc(session.id);
      batch.update(sessionRef, {
        ...updated.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(FirestorePaths.userStoryChoices(_authUid!).doc(), {
        'sessionId': session.id,
        'sceneId': sceneId,
        'choiceId': choiceId,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } else {
      await _upsertLocal(updated);
    }
    return updated;
  }

  Future<StorySession> saveReflection({
    required StorySession session,
    required String prompt,
    required String selectedAnswer,
    String? customAnswer,
  }) async {
    final updated = session.copyWith(
      reflectionAnswer: selectedAnswer,
      customReflection: customAnswer,
      currentSceneId: StoryScenes.complete,
      progressPercent: 25,
      status: StorySessionStatus.completed,
    );

    if (_useCloud) {
      final batch = _firestore.batch();
      final sessionRef = FirestorePaths.userStorySessions(_authUid!).doc(session.id);
      batch.update(sessionRef, {
        ...updated.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      batch.set(FirestorePaths.userReflections(_authUid!).doc(), {
        'sessionId': session.id,
        'prompt': prompt,
        'selectedAnswer': selectedAnswer,
        ?customAnswer: customAnswer,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } else {
      await _upsertLocal(updated);
    }
    return updated;
  }

  Future<List<StorySession>> _loadLocal() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey);
    if (raw == null) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .map((e) => StorySession.fromMap(
                (e as Map<String, dynamic>)['id'] as String? ?? '',
                e,
              ))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _upsertLocal(StorySession session) async {
    final all = await _loadLocal();
    all.removeWhere((s) => s.id == session.id);
    all.insert(0, session);
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    await prefs.setString(
      _localKey,
      jsonEncode(
        all
            .map(
              (s) => {
                'id': s.id,
                ...s.toMap(),
                'createdAt': s.createdAt?.toIso8601String(),
              },
            )
            .toList(),
      ),
    );
  }
}
