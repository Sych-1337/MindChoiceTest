import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

/// Client platform dimension for Firestore partitioning (web / android / ios).
enum AppPlatform {
  android('android'),
  ios('ios'),
  web('web');

  const AppPlatform(this.slug);

  final String slug;

  static AppPlatform get current {
    if (kIsWeb) return AppPlatform.web;
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => AppPlatform.ios,
      TargetPlatform.android => AppPlatform.android,
      _ => AppPlatform.web,
    };
  }

  static AppPlatform? tryParse(String? value) {
    if (value == null) return null;
    for (final platform in AppPlatform.values) {
      if (platform.slug == value) return platform;
    }
    return null;
  }
}
