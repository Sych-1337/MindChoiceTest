enum PersonalizationSensitivity {
  low,
  medium,
}

enum PersonalizationFieldId {
  lifeArea,
  currentState,
  archetype,
  storyWorld,
  desiredStrength,
  ageRange,
  narrativeVoice,
  preferredName,
  aiEditChat,
}

class PersonalizationFieldInfo {
  const PersonalizationFieldInfo({
    required this.id,
    required this.sensitivity,
    required this.sentToExternalAi,
    required this.storedOnDevice,
    required this.localGreetingOnly,
  });

  final PersonalizationFieldId id;
  final PersonalizationSensitivity sensitivity;
  final bool sentToExternalAi;
  final bool storedOnDevice;
  final bool localGreetingOnly;
}

abstract final class PersonalizationCatalog {
  static const fields = <PersonalizationFieldInfo>[
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.lifeArea,
      sensitivity: PersonalizationSensitivity.low,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.currentState,
      sensitivity: PersonalizationSensitivity.low,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.archetype,
      sensitivity: PersonalizationSensitivity.low,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.storyWorld,
      sensitivity: PersonalizationSensitivity.low,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.desiredStrength,
      sensitivity: PersonalizationSensitivity.low,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.ageRange,
      sensitivity: PersonalizationSensitivity.medium,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.narrativeVoice,
      sensitivity: PersonalizationSensitivity.medium,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.preferredName,
      sensitivity: PersonalizationSensitivity.medium,
      sentToExternalAi: false,
      storedOnDevice: true,
      localGreetingOnly: true,
    ),
    PersonalizationFieldInfo(
      id: PersonalizationFieldId.aiEditChat,
      sensitivity: PersonalizationSensitivity.medium,
      sentToExternalAi: true,
      storedOnDevice: true,
      localGreetingOnly: false,
    ),
  ];
}
