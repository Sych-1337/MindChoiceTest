import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:mind_choices_app/core/config/ai_runtime_config.dart';
import 'package:mind_choices_app/core/network/ai_request_context.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/privacy/data/ai_payload_sanitizer.dart';

class HeroinePortraitException implements Exception {
  const HeroinePortraitException(this.message);

  final String message;

  @override
  String toString() => message;
}

abstract class HeroinePortraitService {
  Future<String> generatePortrait(Heroine heroine);
}

class RemoteHeroinePortraitService implements HeroinePortraitService {
  RemoteHeroinePortraitService({
    required this.baseUrl,
    required this.appId,
    required this.rtdbApp,
    http.Client? client,
    this.timeout = const Duration(seconds: 120),
  }) : _client = client ?? http.Client();

  final String baseUrl;
  final String appId;
  final String rtdbApp;
  final Duration timeout;
  final http.Client _client;

  static const _capability = 'heroine_portrait_generate';

  @override
  Future<String> generatePortrait(Heroine heroine) async {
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
            'heroine': AiPayloadSanitizer.heroinePortraitPayload(heroine),
          }),
        )
        .timeout(timeout);

    if (response.statusCode == 200) {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      final imageBase64 = body['imageBase64'];
      if (imageBase64 is String && imageBase64.trim().isNotEmpty) {
        return imageBase64;
      }
      throw const HeroinePortraitException('AI server returned an empty portrait.');
    }

    throw HeroinePortraitException(_mapError(response));
  }

  String _mapError(http.Response response) {
    String? code;
    try {
      final body = jsonDecode(response.body) as Map<String, dynamic>;
      code = body['error']?.toString();
    } catch (_) {
      code = null;
    }

    return switch (response.statusCode) {
      400 => 'Portrait request was rejected. Check heroine data and try again.',
      403 => 'MindChoices test contour is disabled on the server.',
      404 => 'Portrait generation is not configured on the server yet. Deploy the latest aiback.',
      429 => 'Portrait generation limit reached. Try again tomorrow.',
      500 => code ?? 'AI server error while generating the portrait.',
      503 => 'AI server database is unavailable. Try again shortly.',
      _ => 'Could not generate portrait (HTTP ${response.statusCode}).',
    };
  }
}

class MockHeroinePortraitService implements HeroinePortraitService {
  @override
  Future<String> generatePortrait(Heroine heroine) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final bytes = await rootBundle.load(heroine.artworkAsset);
    return base64Encode(bytes.buffer.asUint8List());
  }
}

HeroinePortraitService createHeroinePortraitService(AiRuntimeConfig config) {
  if (!config.shouldUseRemoteAi) {
    return MockHeroinePortraitService();
  }
  return RemoteHeroinePortraitService(
    baseUrl: config.baseUrl,
    appId: config.appId,
    rtdbApp: config.rtdbApp,
  );
}
