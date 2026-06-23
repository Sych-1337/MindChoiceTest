class AiRuntimeConfig {
  const AiRuntimeConfig({
    required this.baseUrl,
    required this.appId,
    required this.rtdbApp,
    required this.useMockAi,
    this.loadedFromRemote = false,
  });

  static const baseUrlKey = 'AI_API_BASE_URL';
  static const appIdKey = 'AI_APP_ID';
  static const rtdbAppKey = 'AI_RTDB_APP';
  static const useMockAiKey = 'USE_MOCK_AI';

  final String baseUrl;
  final String appId;
  final String rtdbApp;
  final bool useMockAi;
  final bool loadedFromRemote;

  bool get shouldUseRemoteAi => !useMockAi && baseUrl.isNotEmpty && appId.isNotEmpty;

  factory AiRuntimeConfig.fallback() {
    return const AiRuntimeConfig(
      baseUrl: '',
      appId: '',
      rtdbApp: '',
      useMockAi: true,
    );
  }

  AiRuntimeConfig copyWith({
    String? baseUrl,
    String? appId,
    String? rtdbApp,
    bool? useMockAi,
    bool? loadedFromRemote,
  }) {
    return AiRuntimeConfig(
      baseUrl: baseUrl ?? this.baseUrl,
      appId: appId ?? this.appId,
      rtdbApp: rtdbApp ?? this.rtdbApp,
      useMockAi: useMockAi ?? this.useMockAi,
      loadedFromRemote: loadedFromRemote ?? this.loadedFromRemote,
    );
  }
}
