enum CoachingChatKind {
  coaching,
  heroineEdit;

  String get storageValue => switch (this) {
        CoachingChatKind.coaching => 'coaching',
        CoachingChatKind.heroineEdit => 'heroine_edit',
      };

  static CoachingChatKind fromStorage(String? raw) {
    return switch (raw) {
      'heroine_edit' => CoachingChatKind.heroineEdit,
      _ => CoachingChatKind.coaching,
    };
  }

  bool get isHeroineEdit => this == CoachingChatKind.heroineEdit;
}
