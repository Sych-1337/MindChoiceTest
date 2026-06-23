import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_firestore_mapper.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:mind_choices_app/features/settings/presentation/settings_provider.dart';

class UserDataExportService {
  Map<String, Object?> buildExport(WidgetRef ref) {
    final profile = ref.read(userProfileProvider);
    final heroine = ref.read(activeHeroineProvider);
    final saved = ref.read(savedHeroinesProvider);
    final settings = ref.read(settingsProvider);

    return {
      'exportedAt': DateTime.now().toIso8601String(),
      'profile': profile == null
          ? null
          : {
              'preferredName': profile.preferredName,
              'ageRange': profile.ageRange?.value,
              'narrativeVoice': profile.narrativeVoice?.value,
              'locale': profile.locale,
              'platform': profile.platform.slug,
            },
      'activeHeroine': heroine == null
          ? null
          : {
              'id': heroine.id,
              ...HeroineFirestoreMapper.toMap(heroine, isActive: true),
              if (heroine.portraitStoragePath != null) 'portraitStoragePath': heroine.portraitStoragePath,
              if (heroine.portraitStorageUri != null) 'portraitStorageUri': heroine.portraitStorageUri,
            },
      'savedHeroinesCount': saved.length,
      'settings': {
        'personalizedSuggestions': settings.personalizedSuggestions,
        'gameReminders': settings.gameReminders,
        'dailyReflection': settings.dailyReflection,
        'newReleases': settings.newReleases,
      },
      'notes': [
        'Recovery codes are intentionally omitted from export.',
        'Portrait images are stored in Firebase Storage when cloud sync is enabled.',
      ],
    };
  }

  String buildPrettyJson(WidgetRef ref) {
    const encoder = JsonEncoder.withIndent('  ');
    return encoder.convert(buildExport(ref));
  }
}
