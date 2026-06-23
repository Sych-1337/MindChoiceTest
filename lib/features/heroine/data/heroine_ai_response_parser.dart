import 'dart:convert';

import 'package:mind_choices_app/features/heroine/domain/heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

/// Parses the slim AI JSON (creative fields only). Full profile is assembled client-side.
abstract final class HeroineAiResponseParser {
  static HeroineAiCreative parseCreative(String raw) {
    final decoded = _decodeJson(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const HeroineAiException('AI response was not a JSON object.');
    }

    return HeroineAiCreative(
      heroineName: _requiredString(decoded, 'heroineName'),
      chapterTitle: _requiredString(decoded, 'chapterTitle'),
      openingLine: _requiredString(decoded, 'openingLine'),
      profileFlavor: _optionalString(decoded, 'profileFlavor') ?? '',
    );
  }

  /// Backward-compatible parse for legacy full JSON responses (mock / old server).
  static GeneratedHeroineContent parseLegacyFull(String raw) {
    final decoded = _decodeJson(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const HeroineAiException('AI response was not a JSON object.');
    }

    final heroineName = _requiredString(decoded, 'heroineName');
    final chapterTitle = _requiredString(decoded, 'chapterTitle');
    final profile = _requiredString(decoded, 'profile');
    final openingLine = _requiredString(decoded, 'openingLine');
    final reflectionPrompt = _requiredString(decoded, 'reflectionPrompt');
    final reflectionOptions = _reflectionOptions(decoded['reflectionOptions']);

    return GeneratedHeroineContent(
      heroineName: heroineName,
      chapterTitle: chapterTitle,
      profile: profile,
      openingLine: openingLine,
      reflectionPrompt: reflectionPrompt,
      reflectionOptions: reflectionOptions,
    );
  }

  static Object? _decodeJson(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) {
      throw const HeroineAiException('AI response was empty.');
    }

    try {
      return jsonDecode(trimmed);
    } catch (_) {
      final fenced = _stripCodeFence(trimmed);
      if (fenced != trimmed) {
        return jsonDecode(fenced);
      }
      final objectSlice = _extractJsonObject(trimmed);
      if (objectSlice != null) {
        return jsonDecode(objectSlice);
      }
      throw const HeroineAiException('Could not parse AI response as JSON.');
    }
  }

  static String _stripCodeFence(String raw) {
    final match = RegExp(r'^```(?:json)?\s*([\s\S]*?)\s*```$', caseSensitive: false).firstMatch(raw);
    return match?.group(1)?.trim() ?? raw;
  }

  static String? _extractJsonObject(String raw) {
    final start = raw.indexOf('{');
    final end = raw.lastIndexOf('}');
    if (start == -1 || end == -1 || end <= start) return null;
    return raw.substring(start, end + 1);
  }

  static String _requiredString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw HeroineAiException('AI response missing "$key".');
    }
    return value.trim();
  }

  static String? _optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) return null;
    final trimmed = value.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String> _reflectionOptions(Object? raw) {
    if (raw is! List) {
      throw const HeroineAiException('AI response missing "reflectionOptions".');
    }
    final options = raw.map((e) => e.toString().trim()).where((e) => e.isNotEmpty).toList();
    if (options.length < 3) {
      throw const HeroineAiException('AI response must include 3 reflection options.');
    }
    return options.take(3).toList();
  }
}

/// Slim creative payload from AI before local assembly.
class HeroineAiCreative {
  const HeroineAiCreative({
    required this.heroineName,
    required this.chapterTitle,
    required this.openingLine,
    required this.profileFlavor,
  });

  final String heroineName;
  final String chapterTitle;
  final String openingLine;
  final String profileFlavor;
}
