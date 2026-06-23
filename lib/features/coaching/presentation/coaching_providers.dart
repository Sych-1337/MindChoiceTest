import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/config/ai_config_provider.dart';
import 'package:mind_choices_app/features/coaching/data/mock_coaching_chat_service.dart';
import 'package:mind_choices_app/features/coaching/data/remote_coaching_chat_service.dart';
import 'package:mind_choices_app/features/coaching/data/coaching_chat_repository.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_service.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_edit_rewrite_service.dart';
import 'package:mind_choices_app/features/privacy/presentation/privacy_providers.dart';

final coachingChatRepositoryProvider = Provider<CoachingChatRepository>((ref) {
  return CoachingChatRepository();
});

final coachingChatServiceProvider = Provider<CoachingChatService>((ref) {
  final config = ref.watch(aiRuntimeConfigProvider);
  final aiDisabled = !ref.watch(aiPersonalizationEnabledProvider);
  if (!config.shouldUseRemoteAi || aiDisabled) {
    return const MockCoachingChatService();
  }
  return RemoteCoachingChatService(
    baseUrl: config.baseUrl,
    appId: config.appId,
    rtdbApp: config.rtdbApp,
  );
});

final coachingChatListProvider = FutureProvider.autoDispose((ref) async {
  return ref.watch(coachingChatRepositoryProvider).listChats();
});

final heroineEditRewriteServiceProvider = Provider<HeroineEditRewriteService>((ref) {
  return HeroineEditRewriteService(config: ref.watch(aiRuntimeConfigProvider));
});
