import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/config/ai_runtime_config.dart';
import 'package:mind_choices_app/core/config/remote_config_service.dart';

final remoteConfigServiceProvider = Provider<RemoteConfigService>((ref) {
  return RemoteConfigService();
});

final aiRuntimeConfigProvider = StateProvider<AiRuntimeConfig>((ref) {
  return AiRuntimeConfig.fallback();
});

final aiConfigReadyProvider = StateProvider<bool>((ref) => false);

Future<void> hydrateAiRuntimeConfig(WidgetRef ref) async {
  final config = await ref.read(remoteConfigServiceProvider).loadAiRuntimeConfig();
  ref.read(aiRuntimeConfigProvider.notifier).state = config;
  ref.read(aiConfigReadyProvider.notifier).state = true;
}
