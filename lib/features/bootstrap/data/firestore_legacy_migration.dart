import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:mind_choices_app/core/platform/app_platform.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';

/// Reads legacy platform-partitioned documents for one-time client migration.
abstract final class FirestoreLegacyMigration {
  static const platforms = AppPlatform.values;

  static Future<DocumentSnapshot<Map<String, dynamic>>?> findLegacyUserDoc(String authUid) async {
    for (final platform in platforms) {
      final snap = await FirestorePaths.legacyUserDoc(platform, authUid).get();
      if (snap.exists) return snap;
    }
    return null;
  }

  static Future<AppPlatform?> findLegacyPlatformWithActiveHeroine(String authUid) async {
    for (final platform in platforms) {
      final snap = await FirestorePaths.legacyUserHeroines(platform, authUid)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();
      if (snap.docs.isNotEmpty) return platform;
    }
    return null;
  }
}
