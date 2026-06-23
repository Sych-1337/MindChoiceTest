/// Web keeps portraits in Firebase Storage; no durable local file cache.
abstract final class HeroinePortraitStorageImpl {
  static Future<String> savePortraitBytes({
    required String heroineId,
    required List<int> bytes,
  }) async {
    return 'web://portraits/$heroineId.png';
  }

  static Future<void> resolvePortraitDirectory() async {}

  static Future<void> deleteLocalPortrait(String localPath) async {}

  static Future<void> deleteLocalPortraitById(String heroineId) async {}
}
