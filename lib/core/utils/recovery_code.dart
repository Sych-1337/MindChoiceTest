import 'dart:math';

/// Six-character recovery codes (uppercase letters + digits, no ambiguous chars).
abstract final class RecoveryCode {
  static const length = 6;

  /// Excludes 0/O, 1/I/L for easier reading aloud.
  static const _charset = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  static final _random = Random.secure();

  static String generate() {
    return List.generate(
      length,
      (_) => _charset[_random.nextInt(_charset.length)],
    ).join();
  }

  static String? normalize(String? raw) {
    if (raw == null) return null;
    final normalized = raw.trim().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), '');
    if (normalized.length != length) return null;
    for (final char in normalized.split('')) {
      if (!_charset.contains(char)) return null;
    }
    return normalized;
  }

  static bool isValid(String? code) => normalize(code) != null;
}
