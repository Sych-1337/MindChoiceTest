import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/security/secure_storage_service.dart';

final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService();
});
