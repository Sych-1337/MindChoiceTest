import 'dart:convert';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/core/firebase/firebase_storage_config.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

abstract final class HeroinePortraitCloudStorage {
  static FirebaseStorage get _storage => FirebaseStorage.instance;

  /// Portrait PNGs from image generation can exceed Firebase's default 1 MiB getData cap.
  static const portraitMaxBytes = 4 * 1024 * 1024;

  static String storagePathFor({
    required String authUid,
    required String heroineId,
  }) {
    return 'users/$authUid/heroines/$heroineId/portrait.png';
  }

  static String gsUriFor({
    required String authUid,
    required String heroineId,
  }) {
    return FirebaseStorageConfig.gsUriForPath(
      storagePathFor(authUid: authUid, heroineId: heroineId),
    );
  }

  static Reference refForPath(String storagePath) {
    return _storage.ref(storagePath);
  }

  static Reference? refForUri(String? storageUri) {
    if (storageUri == null || storageUri.isEmpty) return null;
    try {
      return _storage.refFromURL(storageUri);
    } catch (_) {
      return null;
    }
  }

  /// Resolves the cloud object path, including legacy heroines that only have [portraitGeneratedAt].
  static String? resolveStoragePath({
    required Heroine heroine,
    String? authUid,
  }) {
    final path = heroine.portraitStoragePath?.trim();
    if (path != null && path.isNotEmpty) return path;

    if (heroine.portraitGeneratedAt == null) return null;
    if (authUid == null || authUid.isEmpty) return null;

    return storagePathFor(authUid: authUid, heroineId: heroine.id);
  }

  static Future<String?> getDownloadUrlForHeroine({
    required Heroine heroine,
    String? authUid,
  }) {
    return getDownloadUrl(
      storageUri: heroine.portraitStorageUri,
      storagePath: resolveStoragePath(heroine: heroine, authUid: authUid),
    );
  }

  static Future<PortraitUploadResult> uploadPortrait({
    required String authUid,
    required String heroineId,
    required String imageBase64,
  }) async {
    final path = storagePathFor(authUid: authUid, heroineId: heroineId);
    final gsUri = FirebaseStorageConfig.gsUriForPath(path);
    final bytes = base64Decode(imageBase64);
    await refForPath(path).putData(
      Uint8List.fromList(bytes),
      SettableMetadata(contentType: 'image/png'),
    );
    return PortraitUploadResult(storagePath: path, storageUri: gsUri);
  }

  static Future<Uint8List> downloadPortrait({
    String? storageUri,
    String? storagePath,
    int maxSizeBytes = 5 * 1024 * 1024,
  }) async {
    if (kIsWeb) return Uint8List(0);

    final ref = refForUri(storageUri) ??
        (storagePath == null || storagePath.isEmpty ? null : refForPath(storagePath));
    if (ref == null) return Uint8List(0);

    try {
      final data = await ref.getData(maxSizeBytes);
      if (data == null || data.isEmpty) return Uint8List(0);
      return Uint8List.fromList(data);
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          'HeroinePortraitCloudStorage: getData failed '
          '(path=$storagePath, uri=$storageUri): $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
      return Uint8List(0);
    }
  }

  static Future<String?> waitForAuthUid({
    Duration timeout = const Duration(seconds: 10),
  }) async {
    final current = FirebaseAuth.instance.currentUser;
    if (current != null) return current.uid;

    try {
      final user = await FirebaseAuth.instance
          .authStateChanges()
          .firstWhere((user) => user != null)
          .timeout(timeout);
      return user?.uid;
    } catch (_) {
      return FirebaseAuth.instance.currentUser?.uid;
    }
  }

  static Future<Uint8List> downloadPortraitForHeroine({
    required Heroine heroine,
    String? authUid,
  }) async {
    final resolvedUid = authUid ?? await waitForAuthUid();
    return downloadPortrait(
      storageUri: heroine.portraitStorageUri,
      storagePath: resolveStoragePath(heroine: heroine, authUid: resolvedUid),
    );
  }

  static Future<PortraitDisplaySource> loadPortraitForDisplay({
    required Heroine heroine,
    String? authUid,
  }) async {
    final resolvedUid = authUid ?? await waitForAuthUid();
    final storagePath = resolveStoragePath(heroine: heroine, authUid: resolvedUid);
    final storageUri = heroine.portraitStorageUri;

    if ((storagePath == null || storagePath.isEmpty) &&
        (storageUri == null || storageUri.isEmpty)) {
      return const PortraitDisplaySource();
    }

    // Web: getData() hits CORS / ClientException in FlutterFire — use signed URL only.
    if (kIsWeb) {
      try {
        final url = await getDownloadUrl(storageUri: storageUri, storagePath: storagePath);
        if (kDebugMode && url != null) {
          debugPrint('HeroinePortraitCloudStorage: web download URL ready for $storagePath');
        }
        return PortraitDisplaySource(downloadUrl: url);
      } catch (error, stackTrace) {
        if (kDebugMode) {
          debugPrint('HeroinePortraitCloudStorage: web URL load failed: $error');
          debugPrintStack(stackTrace: stackTrace);
        }
        return const PortraitDisplaySource();
      }
    }

    final bytes = await downloadPortrait(storageUri: storageUri, storagePath: storagePath);
    if (bytes.isNotEmpty) {
      return PortraitDisplaySource(bytes: bytes);
    }

    final url = await getDownloadUrl(storageUri: storageUri, storagePath: storagePath);
    return PortraitDisplaySource(downloadUrl: url);
  }

  static Future<String?> getDownloadUrl({
    String? storageUri,
    String? storagePath,
  }) async {
    final ref = refForUri(storageUri) ??
        (storagePath == null || storagePath.isEmpty ? null : refForPath(storagePath));
    if (ref == null) return null;
    try {
      return await ref.getDownloadURL();
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint(
          'HeroinePortraitCloudStorage: getDownloadURL failed '
          '(path=$storagePath, uri=$storageUri): $error',
        );
        debugPrintStack(stackTrace: stackTrace);
      }
      return null;
    }
  }

  static Future<void> deletePortrait({
    String? storageUri,
    String? storagePath,
  }) async {
    final ref = refForUri(storageUri) ??
        (storagePath == null || storagePath.isEmpty ? null : refForPath(storagePath));
    if (ref == null) return;

    try {
      await ref.delete();
    } on FirebaseException catch (error) {
      if (error.code == 'object-not-found') return;
      rethrow;
    }
  }
}

class PortraitUploadResult {
  const PortraitUploadResult({
    required this.storagePath,
    required this.storageUri,
  });

  final String storagePath;
  final String storageUri;
}

class PortraitDisplaySource {
  const PortraitDisplaySource({this.bytes, this.downloadUrl});

  final Uint8List? bytes;
  final String? downloadUrl;

  bool get isEmpty =>
      (bytes == null || bytes!.isEmpty) && (downloadUrl == null || downloadUrl!.isEmpty);
}
