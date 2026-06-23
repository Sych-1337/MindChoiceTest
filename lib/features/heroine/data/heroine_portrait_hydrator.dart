import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_cloud_storage.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

abstract final class HeroinePortraitHydrator {
  static Future<Heroine> hydrateIfNeeded({
    required Heroine heroine,
    required String? authUid,
  }) async {
    if (authUid == null) return heroine;

    final storagePath = HeroinePortraitCloudStorage.resolveStoragePath(
      heroine: heroine,
      authUid: authUid,
    );
    final storageUri = heroine.portraitStorageUri;
    if ((storagePath == null || storagePath.isEmpty) &&
        (storageUri == null || storageUri.isEmpty)) {
      return heroine;
    }

    if (kIsWeb) {
      return heroine;
    }

    final existingLocal = HeroinePortraitStorage.resolveDisplayPath(heroine.portraitLocalPath);
    if (existingLocal != null) return heroine;

    try {
      final data = await HeroinePortraitCloudStorage.downloadPortrait(
        storageUri: storageUri,
        storagePath: storagePath,
      );
      if (data.isEmpty) return heroine;

      final localPath = await HeroinePortraitStorage.savePortraitBytes(
        heroineId: heroine.id,
        bytes: data,
      );
      return heroine.copyWith(portraitLocalPath: localPath);
    } catch (_) {
      return heroine;
    }
  }

  static Future<List<Heroine>> hydrateAll({
    required List<Heroine> heroines,
    required String? authUid,
  }) async {
    if (authUid == null || heroines.isEmpty) return heroines;

    final hydrated = <Heroine>[];
    for (final heroine in heroines) {
      hydrated.add(await hydrateIfNeeded(heroine: heroine, authUid: authUid));
    }
    return hydrated;
  }
}
