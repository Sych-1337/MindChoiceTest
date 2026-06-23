import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mind_choices_app/core/config/ai_runtime_config.dart';
import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/network/ai_request_context.dart';
import 'package:mind_choices_app/features/coaching/data/heroine_edit_rewrite_prompt.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_edit_patch.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class HeroineEditRewriteService {
  HeroineEditRewriteService({
    required this.config,
    http.Client? client,
    this.timeout = const Duration(seconds: 45),
  }) : _client = client ?? http.Client();

  final AiRuntimeConfig config;
  final http.Client _client;
  final Duration timeout;

  static const _capability = 'heroine_coaching_chat';

  Future<HeroineEditPatch?> synthesizePatch({
    required Heroine heroine,
    required List<CoachingMessage> messages,
    required AppLanguage language,
  }) async {
    if (!config.shouldUseRemoteAi) {
      return _mockPatch(heroine, messages);
    }

    final root = config.baseUrl;
    final uri = Uri.parse('$root/v1/ai/$_capability');
    final anonymousId = await AiRequestContext.resolveAnonymousId();

    final response = await _client
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'x-anonymous-id': anonymousId,
            'x-app-id': config.appId,
            'x-rtdb-app': config.rtdbApp,
          },
          body: jsonEncode({
            'prompt': HeroineEditRewritePrompt.buildFinalizeUserPrompt(
              heroine: heroine,
              messages: messages,
            ),
            'systemPrompt': HeroineEditRewritePrompt.systemPrompt(
              heroine: heroine,
              language: language,
            ),
          }),
        )
        .timeout(timeout);

    if (response.statusCode != 200) {
      throw CoachingChatException('Could not synthesize heroine changes.');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    final text = body['text'];
    if (text is! String || text.trim().isEmpty) return null;
    return HeroineEditPatch.tryParse(text);
  }

  HeroineEditPatch? _mockPatch(Heroine heroine, List<CoachingMessage> messages) {
    final userText = messages.where((m) => m.isUser).map((m) => m.content.toLowerCase()).join(' ');
    if (userText.isEmpty) return null;

    final wantsWhiteHair = userText.contains('white') && userText.contains('hair');
    final wantsBlueEyes = userText.contains('blue') && userText.contains('eye');
    if (!wantsWhiteHair && !wantsBlueEyes) return null;

    final profileParts = <String>[heroine.aiProfile.trim()];
    if (wantsWhiteHair) {
      profileParts.add(
        '${heroine.heroineName} carries snow-white hair that catches the light like a quiet promise.',
      );
    }
    if (wantsBlueEyes) {
      profileParts.add(
        'Her blue eyes hold the same clarity she is learning to trust in herself.',
      );
    }

    return HeroineEditPatch(
      traits: [
        if (wantsWhiteHair) 'White hair',
        if (wantsBlueEyes) 'Blue eyes',
      ],
      aiProfile: profileParts.join('\n\n'),
    );
  }
}
