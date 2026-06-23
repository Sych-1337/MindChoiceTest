import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mind_choices_app/core/network/ai_request_context.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/features/coaching/data/coaching_chat_prompt.dart';
import 'package:mind_choices_app/features/coaching/data/heroine_edit_chat_prompt.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class RemoteCoachingChatService implements CoachingChatService {
  RemoteCoachingChatService({
    required this.baseUrl,
    required this.appId,
    required this.rtdbApp,
    http.Client? client,
    this.timeout = const Duration(seconds: 45),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String appId;
  final String rtdbApp;
  final Duration timeout;
  final http.Client _client;

  static const _capability = 'heroine_coaching_chat';

  @override
  Future<String> generateReply({
    required Heroine heroine,
    required List<CoachingMessage> history,
    required String userMessage,
    required AppLanguage language,
    CoachingChatKind kind = CoachingChatKind.coaching,
  }) async {
    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final uri = Uri.parse('$root/v1/ai/$_capability');
    final anonymousId = await AiRequestContext.resolveAnonymousId();
    final isEdit = kind.isHeroineEdit;

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-anonymous-id': anonymousId,
            'x-app-id': appId,
            'x-rtdb-app': rtdbApp,
          },
          body: jsonEncode({
            'prompt': isEdit
                ? HeroineEditChatPrompt.buildUserPrompt(
                    heroine: heroine,
                    history: history,
                    userMessage: userMessage,
                  )
                : CoachingChatPrompt.buildUserPrompt(
                    heroine: heroine,
                    history: history,
                    userMessage: userMessage,
                  ),
            'systemPrompt': isEdit
                ? HeroineEditChatPrompt.systemPrompt(heroine: heroine, language: language)
                : CoachingChatPrompt.systemPrompt(heroine: heroine, language: language),
          }),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final text = body['text'];
      if (text is String && text.trim().isNotEmpty) {
        return text.trim();
      }
      throw const CoachingChatException('AI server returned an empty reply.');
    }

    throw _mapError(response);
  }

  CoachingChatException _mapError(http.Response response) {
    final message = switch (response.statusCode) {
      404 => 'Coaching chat is not configured on the server yet.',
      429 => 'Daily coaching message limit reached. Try again tomorrow.',
      503 => 'AI server is unavailable. Try again shortly.',
      _ => 'Could not reach your coach right now. Please try again.',
    };
    return CoachingChatException(message, statusCode: response.statusCode);
  }
}
