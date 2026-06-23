import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';

enum CoachingMessageRole { user, assistant }

class CoachingMessage {
  const CoachingMessage({
    required this.id,
    required this.role,
    required this.content,
    required this.createdAt,
  });

  final String id;
  final CoachingMessageRole role;
  final String content;
  final DateTime createdAt;

  bool get isUser => role == CoachingMessageRole.user;

  Map<String, Object?> toMap() {
    return {
      'role': role.name,
      'content': content,
      'createdAt': createdAt,
    };
  }

  factory CoachingMessage.fromMap(String id, Map<String, dynamic> data) {
    return CoachingMessage(
      id: id,
      role: CoachingMessageRole.values.firstWhere(
        (r) => r.name == data['role'],
        orElse: () => CoachingMessageRole.assistant,
      ),
      content: data['content'] as String? ?? '',
      createdAt: _parseDate(data['createdAt']) ?? DateTime.now(),
    );
  }

  static DateTime? _parseDate(Object? raw) {
    if (raw is Timestamp) return raw.toDate();
    if (raw is DateTime) return raw;
    if (raw is String) return DateTime.tryParse(raw);
    return null;
  }
}

class CoachingChatSummary {
  const CoachingChatSummary({
    required this.id,
    required this.heroineId,
    required this.heroineName,
    this.title,
    this.preview,
    this.createdAt,
    this.updatedAt,
    this.kind = CoachingChatKind.coaching,
  });

  final String id;
  final String heroineId;
  final String heroineName;
  final String? title;
  final String? preview;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final CoachingChatKind kind;

  factory CoachingChatSummary.fromMap(String id, Map<String, dynamic> data) {
    return CoachingChatSummary(
      id: id,
      heroineId: data['heroineId'] as String? ?? '',
      heroineName: data['heroineName'] as String? ?? 'Heroine',
      title: data['title'] as String?,
      preview: data['preview'] as String?,
      createdAt: CoachingMessage._parseDate(data['createdAt']),
      updatedAt: CoachingMessage._parseDate(data['updatedAt']),
      kind: CoachingChatKind.fromStorage(data['kind'] as String?),
    );
  }
}

class CoachingChatSession {
  const CoachingChatSession({
    required this.summary,
    this.messages = const [],
  });

  final CoachingChatSummary summary;
  final List<CoachingMessage> messages;
}
