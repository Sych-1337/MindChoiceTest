import 'dart:convert';

import 'package:mind_choices_app/features/heroine/data/heroine_firestore_mapper.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Device-local fallback when Firebase Auth / Firestore is unavailable.
class LocalHeroineStore {
  LocalHeroineStore({SharedPreferences? prefs}) : _prefs = prefs;

  final SharedPreferences? _prefs;

  static const _activeHeroineKey = 'mindchoices_local_active_heroine';
  static const _savedHeroinesKey = 'mindchoices_local_saved_heroines';

  Future<Heroine?> loadActiveHeroine() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getString(_activeHeroineKey);
    if (raw == null) return null;
    return _decodeHeroine(raw);
  }

  Future<List<Heroine>> loadAllHeroines() async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_savedHeroinesKey) ?? const [];
    return raw.map(_decodeHeroine).whereType<Heroine>().toList();
  }

  Future<void> saveActiveHeroine(Heroine heroine) async {
    final prefs = _prefs ?? await SharedPreferences.getInstance();
    final encoded = _encodeHeroine(heroine);
    final existing = prefs.getStringList(_savedHeroinesKey) ?? <String>[];
    final updatedList = [
      encoded,
      ...existing.where((item) {
        final decoded = _decodeHeroine(item);
        return decoded?.id != heroine.id;
      }),
    ];

    await prefs.setString(_activeHeroineKey, encoded);
    await prefs.setStringList(_savedHeroinesKey, updatedList);
  }

  static String _encodeHeroine(Heroine heroine) {
    return jsonEncode({
      'id': heroine.id,
      ...HeroineFirestoreMapper.toMap(heroine, isActive: true),
      'createdAt': heroine.createdAt?.toIso8601String(),
      if (heroine.portraitLocalPath != null) 'portraitLocalPath': heroine.portraitLocalPath,
    });
  }

  static Heroine? _decodeHeroine(String raw) {
    try {
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final id = data['id'] as String?;
      if (id == null) return null;
      return HeroineFirestoreMapper.fromMap(id, data);
    } catch (_) {
      return null;
    }
  }
}
