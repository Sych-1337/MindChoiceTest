import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:mind_choices_app/core/network/ai_request_context.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_ai_response_parser.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_generation_prompt.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_content_assembler.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class RemoteHeroineAiService implements HeroineAiService {
  RemoteHeroineAiService({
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

  static const _capability = 'heroine_generate';

  @override
  Future<GeneratedHeroineContent> generateHeroine(HeroineCreationInput input) async {
    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final uri = Uri.parse('$root/v1/ai/$_capability');
    final anonymousId = await AiRequestContext.resolveAnonymousId();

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
            'prompt': HeroineGenerationPrompt.buildCompactUserPrompt(input),
            // Compatibility with older aiback deploys that omit the server-side json hint.
            'systemPrompt': 'Return valid json only.',
          }),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final text = body['text'];
      if (text is! String || text.trim().isEmpty) {
        throw const HeroineAiException('AI server returned an empty response.');
      }
      final creative = HeroineAiResponseParser.parseCreative(text);
      return HeroineContentAssembler.assemble(input: input, ai: creative);
    }

    throw _mapError(response);
  }

  HeroineAiException _mapError(http.Response response) {
    String? code;
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      code = body['error']?.toString();
    } catch (_) {
      code = null;
    }

    final message = switch (response.statusCode) {
      400 => 'Request rejected by AI server. Check app headers and anonymous id.',
      403 => 'MindChoices test contour is disabled on the server.',
      404 => 'Heroine generation is not configured on the server yet.',
      429 => 'Daily heroine generation limit reached. Try again tomorrow.',
      500 => _serverErrorMessage(code) ??
          'AI server error. Deploy the latest aiback or set USE_MOCK_AI=true for local testing.',
      503 => 'AI server database is unavailable. Try again shortly.',
      _ => 'We could not generate your heroine right now. Please try again.',
    };

    return HeroineAiException(message, statusCode: response.statusCode, code: code);
  }

  String? _serverErrorMessage(String? code) {
    if (code == null) return null;
    if (code.contains('json') && code.contains('response_format')) {
      return 'AI server needs an update (json response mode). Set USE_MOCK_AI=true or redeploy aiback.';
    }
    return null;
  }
}
