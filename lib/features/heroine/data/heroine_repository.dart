import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_legacy_migration.dart';
import 'package:mind_choices_app/features/bootstrap/data/firestore_paths.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_firestore_mapper.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class HeroineRepository {
  HeroineRepository({
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  })  : _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  String? get _authUid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>>? _heroinesRef() {
    final authUid = _authUid;
    if (authUid == null) return null;
    return FirestorePaths.userHeroines(authUid);
  }

  Future<Heroine?> loadActiveHeroine() async {
    final authUid = _authUid;
    if (authUid == null) return null;

    final heroine = await _loadActiveFrom(FirestorePaths.userHeroines(authUid));
    if (heroine != null) return heroine;

    return _migrateActiveHeroineFromLegacy(authUid);
  }

  Future<List<Heroine>> loadAllHeroines() async {
    final authUid = _authUid;
    if (authUid == null) return [];

    final fromCurrent = await _loadAllFrom(FirestorePaths.userHeroines(authUid));
    if (fromCurrent.isNotEmpty) return fromCurrent;

    for (final platform in FirestoreLegacyMigration.platforms) {
      final legacy = await _loadAllFrom(FirestorePaths.legacyUserHeroines(platform, authUid));
      if (legacy.isEmpty) continue;

      for (final heroine in legacy) {
        await _saveToRef(FirestorePaths.userHeroines(authUid), heroine);
      }
      return _loadAllFrom(FirestorePaths.userHeroines(authUid));
    }

    return [];
  }

  Future<void> saveActiveHeroine(Heroine heroine) async {
    final ref = _heroinesRef();
    if (ref == null) {
      throw StateError('Not authenticated.');
    }
    await _saveToRef(ref, heroine);
  }

  Future<Heroine?> loadActiveHeroineForUser(String authUid) async {
    final heroine = await _loadActiveFrom(FirestorePaths.userHeroines(authUid));
    if (heroine != null) return heroine;

    for (final platform in FirestoreLegacyMigration.platforms) {
      final legacy = await _loadActiveFrom(FirestorePaths.legacyUserHeroines(platform, authUid));
      if (legacy != null) return legacy;
    }
    return null;
  }

  Future<Heroine?> _migrateActiveHeroineFromLegacy(String authUid) async {
    for (final platform in FirestoreLegacyMigration.platforms) {
      final legacy = await _loadActiveFrom(FirestorePaths.legacyUserHeroines(platform, authUid));
      if (legacy == null) continue;

      await _saveToRef(FirestorePaths.userHeroines(authUid), legacy);
      return legacy;
    }
    return null;
  }

  Future<Heroine?> _loadActiveFrom(CollectionReference<Map<String, dynamic>> ref) async {
    final snap = await ref.where('isActive', isEqualTo: true).limit(1).get();
    if (snap.docs.isEmpty) return null;
    final doc = snap.docs.first;
    return HeroineFirestoreMapper.fromMap(doc.id, doc.data());
  }

  Future<List<Heroine>> _loadAllFrom(CollectionReference<Map<String, dynamic>> ref) async {
    final snap = await ref.orderBy('updatedAt', descending: true).get();
    return snap.docs
        .map((doc) => HeroineFirestoreMapper.fromMap(doc.id, doc.data()))
        .toList();
  }

  Future<void> _saveToRef(
    CollectionReference<Map<String, dynamic>> ref,
    Heroine heroine,
  ) async {
    final batch = _firestore.batch();
    final activeSnap = await ref.where('isActive', isEqualTo: true).get();
    for (final doc in activeSnap.docs) {
      if (doc.id == heroine.id) continue;
      batch.update(doc.reference, {
        'isActive': false,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    batch.set(
      ref.doc(heroine.id),
      {
        ...HeroineFirestoreMapper.toMap(heroine, isActive: true),
        'createdAt': heroine.createdAt ?? FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    await batch.commit();
  }
}
