import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/core/platform/platform_local_file.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage_io.dart'
    if (dart.library.html) 'package:mind_choices_app/features/heroine/data/heroine_portrait_storage_web.dart';

abstract final class HeroinePortraitStorage {
  static Future<String> savePortrait({
    required String heroineId,
    required String imageBase64,
  }) {
    return savePortraitBytes(
      heroineId: heroineId,
      bytes: base64Decode(imageBase64),
    );
  }

  static Future<String> savePortraitBytes({
    required String heroineId,
    required List<int> bytes,
  }) {
    return HeroinePortraitStorageImpl.savePortraitBytes(
      heroineId: heroineId,
      bytes: bytes,
    );
  }

  static Future<void> deleteLocalPortrait(String localPath) {
    return HeroinePortraitStorageImpl.deleteLocalPortrait(localPath);
  }

  static Future<void> deleteLocalPortraitById(String heroineId) {
    return HeroinePortraitStorageImpl.deleteLocalPortraitById(heroineId);
  }

  static Future<dynamic> resolvePortraitDirectory() {
    return HeroinePortraitStorageImpl.resolvePortraitDirectory();
  }

  static String? resolveDisplayPath(String? portraitLocalPath) {
    if (portraitLocalPath == null || portraitLocalPath.isEmpty) return null;
    if (kIsWeb) return null;
    if (!platformLocalFileExists(portraitLocalPath)) return null;
    return portraitLocalPath;
  }
}
