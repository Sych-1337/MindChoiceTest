import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/config/ai_config_provider.dart';
import 'package:mind_choices_app/features/heroine/data/mock_heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/data/remote_heroine_ai_service.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_ai_service.dart';

final heroineAiServiceProvider = Provider<HeroineAiService>((ref) {
  final config = ref.watch(aiRuntimeConfigProvider);
  if (!config.shouldUseRemoteAi) {
    return const MockHeroineAiService();
  }

  return RemoteHeroineAiService(
    baseUrl: config.baseUrl,
    appId: config.appId,
    rtdbApp: config.rtdbApp,
  );
});
