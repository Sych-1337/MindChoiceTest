/// Firebase Storage bucket for heroine portraits and other user media.
abstract final class FirebaseStorageConfig {
  static const bucket = 'mindchoicesai.firebasestorage.app';

  static const gsBucketUri = 'gs://$bucket';

  static String gsUriForPath(String storagePath) {
    final normalized = storagePath.startsWith('/') ? storagePath.substring(1) : storagePath;
    return '$gsBucketUri/$normalized';
  }
}
