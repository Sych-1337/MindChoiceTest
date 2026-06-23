import 'dart:convert';

import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class HeroineEditPatch {
  const HeroineEditPatch({
    this.heroineName,
    this.chapterTitle,
    this.aiProfile,
    this.openingLine,
    this.traits,
    this.worldAtmosphere,
    this.strengthJourney,
    this.innerTension,
    this.archetype,
    this.storyWorld,
    this.desiredStrength,
  });

  final String? heroineName;
  final String? chapterTitle;
  final String? aiProfile;
  final String? openingLine;
  final List<String>? traits;
  final String? worldAtmosphere;
  final String? strengthJourney;
  final String? innerTension;
  final Archetype? archetype;
  final StoryWorld? storyWorld;
  final DesiredStrength? desiredStrength;

  bool get isEmpty =>
      heroineName == null &&
      chapterTitle == null &&
      aiProfile == null &&
      openingLine == null &&
      traits == null &&
      worldAtmosphere == null &&
      strengthJourney == null &&
      innerTension == null &&
      archetype == null &&
      storyWorld == null &&
      desiredStrength == null;

  Heroine apply(Heroine source) {
    return source.copyWith(
      heroineName: heroineName,
      chapterTitle: chapterTitle,
      aiProfile: aiProfile,
      openingLine: openingLine,
      traits: traits == null ? null : mergeTraits(source.traits, traits!),
      worldAtmosphere: worldAtmosphere,
      strengthJourney: strengthJourney,
      innerTension: innerTension,
      archetype: archetype,
      storyWorld: storyWorld,
      desiredStrength: desiredStrength,
    );
  }

  /// Merges trait lists without duplicates (case-insensitive).
  static List<String> mergeTraits(List<String> existing, List<String> incoming) {
    final seen = <String>{};
    final merged = <String>[];
    for (final trait in [...existing, ...incoming]) {
      final normalized = trait.trim();
      if (normalized.isEmpty) continue;
      final key = normalized.toLowerCase();
      if (seen.contains(key)) continue;
      seen.add(key);
      merged.add(normalized);
    }
    return merged;
  }

  List<String> changedFieldLabels() {
    final labels = <String>[];
    if (heroineName != null) labels.add('name');
    if (chapterTitle != null) labels.add('chapter');
    if (aiProfile != null) labels.add('profile');
    if (openingLine != null) labels.add('opening line');
    if (traits != null) labels.add('traits');
    if (worldAtmosphere != null) labels.add('world mood');
    if (strengthJourney != null) labels.add('strength journey');
    if (innerTension != null) labels.add('inner tension');
    if (archetype != null) labels.add('archetype');
    if (storyWorld != null) labels.add('story world');
    if (desiredStrength != null) labels.add('strength');
    return labels;
  }

  static String stripFromDisplay(String message) {
    return message.replaceAll(RegExp(r'```(?:json)?\s*[\s\S]*?\s*```', caseSensitive: false), '').trim();
  }

  static HeroineEditPatch? tryParse(String message) {
    final candidates = <String>[
      ..._fencedJsonBlocks(message),
      ..._inlineJsonObjects(message),
    ];

    for (final raw in candidates) {
      try {
        final data = jsonDecode(raw) as Map<String, dynamic>;
        final patch = _fromMap(data);
        if (!patch.isEmpty) return patch;
      } catch (_) {
        continue;
      }
    }
    return null;
  }

  static Iterable<String> _fencedJsonBlocks(String message) sync* {
    final pattern = RegExp(r'```(?:json)?\s*([\s\S]*?)\s*```', caseSensitive: false);
    for (final match in pattern.allMatches(message)) {
      final block = match.group(1)?.trim();
      if (block != null && block.startsWith('{')) yield block;
    }
  }

  static Iterable<String> _inlineJsonObjects(String message) sync* {
    final start = message.indexOf('{');
    final end = message.lastIndexOf('}');
    if (start != -1 && end > start) {
      yield message.substring(start, end + 1);
    }
  }

  static HeroineEditPatch _fromMap(Map<String, dynamic> data) {
    return HeroineEditPatch(
      heroineName: _stringOrNull(data['heroineName']),
      chapterTitle: _stringOrNull(data['chapterTitle']),
      aiProfile: _stringOrNull(data['aiProfile']),
      openingLine: _stringOrNull(data['openingLine']),
      traits: _stringListOrNull(data['traits']),
      worldAtmosphere: _stringOrNull(data['worldAtmosphere']),
      strengthJourney: _stringOrNull(data['strengthJourney']),
      innerTension: _stringOrNull(data['innerTension']),
      archetype: _enumByValue(data['archetype'], Archetype.values),
      storyWorld: _enumByValue(data['storyWorld'], StoryWorld.values),
      desiredStrength: _enumByValue(data['desiredStrength'], DesiredStrength.values),
    );
  }

  static String? _stringOrNull(Object? raw) {
    if (raw is! String) return null;
    final trimmed = raw.trim();
    return trimmed.isEmpty ? null : trimmed;
  }

  static List<String>? _stringListOrNull(Object? raw) {
    if (raw is! List) return null;
    final values = raw.map((item) => item.toString().trim()).where((item) => item.isNotEmpty).toList();
    return values.isEmpty ? null : values;
  }

  static T? _enumByValue<T>(Object? raw, List<T> values) {
    if (raw == null) return null;
    final key = raw.toString().trim().toLowerCase();
    for (final value in values) {
      final dynamic candidate = value;
      if (candidate.value == key) return value;
    }
    return null;
  }
}
