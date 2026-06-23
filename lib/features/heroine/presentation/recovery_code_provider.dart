import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';

/// Resolves the user's 6-character recovery code (cloud profile or local cache).
final recoveryCodeProvider = FutureProvider<String?>((ref) async {
  final profile = ref.watch(userProfileProvider);
  if (profile != null && profile.recoveryCode.isNotEmpty) {
    return profile.recoveryCode;
  }

  final repo = ref.watch(userRepositoryProvider);
  final cached = await repo.getCachedRecoveryCode();
  if (cached != null && cached.isNotEmpty) return cached;

  if (repo.currentAuthUid == null) return null;

  try {
    final ensured = await repo.ensureProfile();
    ref.read(userProfileProvider.notifier).state = ensured;
    return ensured.recoveryCode;
  } catch (_) {
    return null;
  }
});
