import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/config/ai_config_provider.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_service.dart';
import 'package:mind_choices_app/features/privacy/presentation/privacy_providers.dart';

final heroinePortraitServiceProvider = Provider<HeroinePortraitService>((ref) {
  final config = ref.watch(aiRuntimeConfigProvider);
  final aiDisabled = !ref.watch(aiPersonalizationEnabledProvider);
  if (!config.shouldUseRemoteAi || aiDisabled) {
    return MockHeroinePortraitService();
  }
  return RemoteHeroinePortraitService(
    baseUrl: config.baseUrl,
    appId: config.appId,
    rtdbApp: config.rtdbApp,
  );
});

final heroinePortraitGeneratingProvider = StateProvider<bool>((ref) => false);
