import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class CoachingChatRepository {
  CoachingChatRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
    SharedPreferences? prefs,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _prefs = prefs;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final SharedPreferences? _prefs;

  static const _localKey = 'mindchoices_coaching_chats';

  String? get _authUid => _auth.currentUser?.uid;

  bool get _useCloud => _authUid != null;

  Future<List<CoachingChatSummary>> listChats() async {
    if (_useCloud) {
      final snap = await FirestorePaths.userCoachingChats(_authUid!)
          .orderBy('updatedAt', descending: true)
          .get();
      return snap.docs.map((doc) => CoachingChatSummary.fromMap(doc.id, doc.data())).toList();
    }
    return _loadLocalSummaries();
  }

  Future<CoachingChatSession?> getSession(String chatId) async {
    if (_useCloud) {
      final chatRef = FirestorePaths.userCoachingChats(_authUid!).doc(chatId);
      final chatSnap = await chatRef.get();
      if (!chatSnap.exists) return null;

      final messagesSnap = await FirestorePaths.chatMessages(_authUid!, chatId)
          .orderBy('createdAt')
          .get();

      return CoachingChatSession(
        summary: CoachingChatSummary.fromMap(chatSnap.id, chatSnap.data() ?? {}),
        messages: messagesSnap.docs
            .map((doc) => CoachingMessage.fromMap(doc.id, doc.data()))
            .toList(),
      );
    }

    final local = await _loadLocalSessions();
    return local.where((s) => s.summary.id == chatId).firstOrNull;
  }

  Future<CoachingChatSession> createChat(
    Heroine heroine, {
    CoachingChatKind kind = CoachingChatKind.coaching,
  }) async {
    final chatId = const Uuid().v4();
    final now = DateTime.now();
    final summary = CoachingChatSummary(
      id: chatId,
      heroineId: heroine.id,
      heroineName: heroine.heroineName,
      title: kind.isHeroineEdit
          ? 'Customize ${heroine.heroineName}'
          : 'Chat with ${heroine.heroineName}',
      preview: kind.isHeroineEdit ? 'Customization session' : 'New conversation',
      createdAt: now,
      updatedAt: now,
      kind: kind,
    );

    if (_useCloud) {
      await FirestorePaths.userCoachingChats(_authUid!).doc(chatId).set({
        'heroineId': heroine.id,
        'heroineName': heroine.heroineName,
        'title': summary.title,
        'preview': summary.preview,
        'kind': kind.storageValue,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _saveLocalSession(CoachingChatSession(summary: summary));
    }

    return CoachingChatSession(summary: summary);
  }

  Future<CoachingChatSession> createEditChat(Heroine heroine) {
    return createChat(heroine, kind: CoachingChatKind.heroineEdit);
  }

  Future<void> appendMessage({
    required String chatId,
    required CoachingMessage message,
    String? preview,
  }) async {
    if (_useCloud) {
      final chatRef = FirestorePaths.userCoachingChats(_authUid!).doc(chatId);
      final messageRef = FirestorePaths.chatMessages(_authUid!, chatId).doc(message.id);

      final batch = _firestore.batch();
      batch.set(messageRef, {
        ...message.toMap(),
        'createdAt': FieldValue.serverTimestamp(),
      });
      final chatUpdates = <String, dynamic>{
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (preview != null) {
        chatUpdates['preview'] = preview;
      }
      batch.update(chatRef, chatUpdates);
      await batch.commit();
      return;
    }

    final sessions = await _loadLocalSessions();
    final index = sessions.indexWhere((s) => s.summary.id == chatId);
    if (index == -1) return;

    final session = sessions[index];
    final updatedSummary = CoachingChatSummary(
      id: session.summary.id,
      heroineId: session.summary.heroineId,
      heroineName: session.summary.heroineName,
      title: session.summary.title,
      preview: preview ?? session.summary.preview,
      createdAt: session.summary.createdAt,
      updatedAt: DateTime.now(),
      kind: session.summary.kind,
    );
    sessions[index] = CoachingChatSession(
      summary: updatedSummary,
      messages: [...session.messages, message],
    );
    await _persistLocal(sessions);
  }

  Future<List<CoachingChatSession>> _loadLocalSessions() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(_localKey);
    if (raw == null) return [];

    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list.map((item) => _sessionFromJson(item as Map<String, dynamic>)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<List<CoachingChatSummary>> _loadLocalSummaries() async {
    final sessions = await _loadLocalSessions();
    return sessions
        .map((s) => s.summary)
        .toList()
      ..sort((a, b) => (b.updatedAt ?? DateTime(0)).compareTo(a.updatedAt ?? DateTime(0)));
  }

  Future<void> _saveLocalSession(CoachingChatSession session) async {
    final sessions = await _loadLocalSessions();
    sessions.removeWhere((s) => s.summary.id == session.summary.id);
    sessions.insert(0, session);
    await _persistLocal(sessions);
  }

  Future<void> _persistLocal(List<CoachingChatSession> sessions) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final encoded = jsonEncode(sessions.map(_sessionToJson).toList());
    await prefs.setString(_localKey, encoded);
  }

  static Map<String, dynamic> _sessionToJson(CoachingChatSession session) {
    return {
      'summary': {
        'id': session.summary.id,
        'heroineId': session.summary.heroineId,
        'heroineName': session.summary.heroineName,
        'title': session.summary.title,
        'preview': session.summary.preview,
        'kind': session.summary.kind.storageValue,
        'createdAt': session.summary.createdAt?.toIso8601String(),
        'updatedAt': session.summary.updatedAt?.toIso8601String(),
      },
      'messages': session.messages
          .map(
            (m) => {
              'id': m.id,
              'role': m.role.name,
              'content': m.content,
              'createdAt': m.createdAt.toIso8601String(),
            },
          )
          .toList(),
    };
  }

  static CoachingChatSession _sessionFromJson(Map<String, dynamic> json) {
    final summaryJson = json['summary'] as Map<String, dynamic>? ?? {};
    final summary = CoachingChatSummary(
      id: summaryJson['id'] as String? ?? '',
      heroineId: summaryJson['heroineId'] as String? ?? '',
      heroineName: summaryJson['heroineName'] as String? ?? 'Heroine',
      title: summaryJson['title'] as String?,
      preview: summaryJson['preview'] as String?,
      createdAt: DateTime.tryParse(summaryJson['createdAt'] as String? ?? ''),
      updatedAt: DateTime.tryParse(summaryJson['updatedAt'] as String? ?? ''),
      kind: CoachingChatKind.fromStorage(summaryJson['kind'] as String?),
    );
    final messages = (json['messages'] as List<dynamic>? ?? [])
        .map((m) => CoachingMessage.fromMap(
              (m as Map<String, dynamic>)['id'] as String? ?? '',
              m,
            ))
        .toList();
    return CoachingChatSession(summary: summary, messages: messages);
  }
}
