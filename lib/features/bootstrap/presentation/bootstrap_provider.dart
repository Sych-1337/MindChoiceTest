import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/core/config/ai_config_provider.dart';
import 'package:mind_choices_app/core/security/secure_storage_provider.dart';
import 'package:mind_choices_app/features/bootstrap/data/bootstrap_service.dart';
import 'package:mind_choices_app/features/bootstrap/data/user_repository.dart';
import 'package:mind_choices_app/features/bootstrap/domain/user_profile.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_repository.dart';
import 'package:mind_choices_app/features/heroine/data/local_heroine_store.dart';
import 'package:mind_choices_app/features/onboarding/data/onboarding_store.dart';
import 'package:mind_choices_app/features/bootstrap/data/remote_recovery_service.dart';

final userRepositoryProvider = Provider<UserRepository>((ref) {
  return UserRepository(secureStorage: ref.watch(secureStorageServiceProvider));
});

final heroineRepositoryProvider = Provider<HeroineRepository>((ref) => HeroineRepository());

final localHeroineStoreProvider = Provider<LocalHeroineStore>((ref) => LocalHeroineStore());

final onboardingStoreProvider = Provider<OnboardingStore>((ref) => OnboardingStore());

final firebaseAuthSessionProvider = StateProvider<FirebaseAuthSession?>((ref) => null);

final bootstrapServiceProvider = Provider<BootstrapService>((ref) {
  return BootstrapService(
    userRepository: ref.watch(userRepositoryProvider),
    heroineRepository: ref.watch(heroineRepositoryProvider),
  );
});

final remoteRecoveryServiceProvider = Provider<RemoteRecoveryService>((ref) {
  final config = ref.watch(aiRuntimeConfigProvider);
  return RemoteRecoveryService(
    baseUrl: config.baseUrl,
    appId: config.appId,
  );
});

final recoveryServiceProvider = Provider<RecoveryService>((ref) {
  return RecoveryService(
    userRepository: ref.watch(userRepositoryProvider),
    heroineRepository: ref.watch(heroineRepositoryProvider),
    remoteRecovery: ref.watch(remoteRecoveryServiceProvider),
  );
});

final userProfileProvider = StateProvider<UserProfile?>((ref) => null);

final bootstrapCompleteProvider = StateProvider<bool>((ref) => false);
