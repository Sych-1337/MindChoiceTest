import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

abstract class CoachingChatService {
  Future<String> generateReply({
    required Heroine heroine,
    required List<CoachingMessage> history,
    required String userMessage,
    required AppLanguage language,
    CoachingChatKind kind = CoachingChatKind.coaching,
  });
}

class CoachingChatException implements Exception {
  const CoachingChatException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
