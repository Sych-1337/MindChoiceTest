import 'dart:io';

import 'package:path_provider/path_provider.dart';

abstract final class HeroinePortraitStorageImpl {
  static Future<String> savePortraitBytes({
    required String heroineId,
    required List<int> bytes,
  }) async {
    final directory = await _portraitDirectory();
    final file = File('${directory.path}/$heroineId.png');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }

  static Future<Directory> resolvePortraitDirectory() => _portraitDirectory();

  static Future<void> deleteLocalPortrait(String localPath) async {
    final file = File(localPath);
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<void> deleteLocalPortraitById(String heroineId) async {
    final directory = await _portraitDirectory();
    final file = File('${directory.path}/$heroineId.png');
    if (await file.exists()) {
      await file.delete();
    }
  }

  static Future<Directory> _portraitDirectory() async {
    final root = await getApplicationDocumentsDirectory();
    final directory = Directory('${root.path}/heroine_portraits');
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }
}
