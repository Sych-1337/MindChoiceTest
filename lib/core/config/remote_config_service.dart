import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:mind_choices_app/core/config/ai_runtime_config.dart';

class RemoteConfigService {
  RemoteConfigService({FirebaseRemoteConfig? remoteConfig})
      : _remoteConfig = remoteConfig ?? FirebaseRemoteConfig.instance;

  final FirebaseRemoteConfig _remoteConfig;

  Future<AiRuntimeConfig> loadAiRuntimeConfig() async {
    try {
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 12),
          minimumFetchInterval: kDebugMode
              ? const Duration(minutes: 1)
              : const Duration(hours: 4),
        ),
      );
      await _remoteConfig.setDefaults({
        AiRuntimeConfig.baseUrlKey: '',
        AiRuntimeConfig.appIdKey: '',
        AiRuntimeConfig.rtdbAppKey: '',
        AiRuntimeConfig.useMockAiKey: 'true',
      });
      await _remoteConfig.fetchAndActivate();

      final config = AiRuntimeConfig(
        baseUrl: _normalizeBaseUrl(_remoteConfig.getString(AiRuntimeConfig.baseUrlKey)),
        appId: _remoteConfig.getString(AiRuntimeConfig.appIdKey).trim(),
        rtdbApp: _remoteConfig.getString(AiRuntimeConfig.rtdbAppKey).trim(),
        useMockAi: _parseBool(_remoteConfig.getString(AiRuntimeConfig.useMockAiKey)),
        loadedFromRemote: true,
      );

      if (kDebugMode) {
        debugPrint(
          'RemoteConfig: loaded (mock=${config.useMockAi}, hasUrl=${config.baseUrl.isNotEmpty}).',
        );
      }
      return config;
    } catch (error, stackTrace) {
      if (kDebugMode) {
        debugPrint('RemoteConfig: failed to load runtime config: $error');
        debugPrintStack(stackTrace: stackTrace);
      }
      return AiRuntimeConfig.fallback();
    }
  }

  static String _normalizeBaseUrl(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    return trimmed.endsWith('/') ? trimmed.substring(0, trimmed.length - 1) : trimmed;
  }

  static bool _parseBool(String raw) {
    switch (raw.trim().toLowerCase()) {
      case 'true':
      case '1':
      case 'yes':
        return true;
      case 'false':
      case '0':
      case 'no':
        return false;
      default:
        return true;
    }
  }
}
