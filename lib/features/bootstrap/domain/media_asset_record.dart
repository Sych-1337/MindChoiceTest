import 'package:cloud_firestore/cloud_firestore.dart';

/// Metadata for user/heroine media stored in Firebase Storage (photos, shared assets).
class MediaAssetRecord {
  const MediaAssetRecord({
    required this.id,
    required this.storagePath,
    required this.contentType,
    this.heroineId,
    this.kind = MediaAssetKind.photo,
    this.createdAt,
  });

  final String id;
  final String storagePath;
  final String contentType;
  final String? heroineId;
  final MediaAssetKind kind;
  final DateTime? createdAt;

  Map<String, Object?> toMap() {
    return {
      'storagePath': storagePath,
      'contentType': contentType,
      if (heroineId != null) 'heroineId': heroineId,
      'kind': kind.value,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory MediaAssetRecord.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return MediaAssetRecord(
      id: doc.id,
      storagePath: data['storagePath'] as String? ?? '',
      contentType: data['contentType'] as String? ?? 'image/jpeg',
      heroineId: data['heroineId'] as String?,
      kind: MediaAssetKind.tryParse(data['kind'] as String?) ?? MediaAssetKind.photo,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }
}

enum MediaAssetKind {
  photo('photo'),
  avatar('avatar'),
  shared('shared');

  const MediaAssetKind(this.value);

  final String value;

  static MediaAssetKind? tryParse(String? value) {
    if (value == null) return null;
    for (final kind in MediaAssetKind.values) {
      if (kind.value == value) return kind;
    }
    return null;
  }
}
