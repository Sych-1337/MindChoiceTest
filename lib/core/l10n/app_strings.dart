import 'package:mind_choices_app/core/l10n/app_language.dart';
import 'package:mind_choices_app/core/l10n/translation_catalog.dart';
import 'package:mind_choices_app/core/l10n/translation_catalog_enums.dart';
import 'package:mind_choices_app/core/l10n/translation_catalog_stories.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_enums.dart';
import 'package:mind_choices_app/features/privacy/domain/personalization_field.dart';

/// Typed access to all localized UI strings.
class AppStrings {
  const AppStrings(this.language);

  final AppLanguage language;

  static final Map<String, Map<AppLanguage, String>> _all = {
    ...kTranslationCatalog,
    ...kStoryTranslations,
    ...kEnumTranslations,
  };

  String t(String key, [Map<String, String>? params]) {
    final map = _all[key];
    var text = map?[language] ?? map?[AppLanguage.en] ?? key;
    if (params != null) {
      for (final entry in params.entries) {
        text = text.replaceAll('{${entry.key}}', entry.value);
      }
    }
    return text;
  }

  // Navigation
  String get navHome => t('nav.home');
  String get navGames => t('nav.games');
  String get navHeroine => t('nav.heroine');
  String get navProfile => t('nav.profile');
  String get navBackToTop => t('nav.backToTop');

  // Common
  String get commonContinue => t('common.continue');
  String get commonCancel => t('common.cancel');
  String get commonOk => t('common.ok');
  String get commonSuccess => t('common.success');
  String get commonNotice => t('common.notice');
  String get commonErrorTitle => t('common.errorTitle');
  String get commonRetry => t('common.retry');
  String get commonGoBack => t('common.goBack');
  String get commonSeeAll => t('common.seeAll');
  String get commonViewAll => t('common.viewAll');
  String get commonComingSoon => t('common.comingSoon');
  String get commonComingSoonEllipsis => t('common.comingSoonEllipsis');
  String get commonPlay => t('common.play');
  String get commonPlayNow => t('common.playNow');
  String get commonLoading => t('common.loading');
  String get commonSaving => t('common.saving');
  String get commonStartOver => t('common.startOver');
  String get commonBack => t('common.back');
  String get commonCoach => t('common.coach');
  String get commonActive => t('common.active');
  String get commonStory => t('common.story');
  String get commonQuote => t('common.quote');
  String get commonSomethingWentWrong => t('common.somethingWentWrong');
  String get commonIUnderstand => t('common.iUnderstand');
  String get commonAll => t('common.all');
  String stepOf(int step, int total) => t('common.stepOf', {'step': '$step', 'total': '$total'});

  // Welcome
  String get welcomeTitle => t('welcome.title');
  String get welcomeSubtitle => t('welcome.subtitle');
  String get welcomeHeroineAwaits => t('welcome.heroineAwaits');
  String get welcomeBody => t('welcome.body');
  String get welcomeCreateHeroine => t('welcome.createHeroine');
  String get welcomeAlreadyHaveOne => t('welcome.alreadyHaveOne');
  String get welcomeTakesOneMinute => t('welcome.takesOneMinute');

  // Language
  String get languageTitle => t('language.title');
  String get languageSubtitle => t('language.subtitle');

  // Onboarding steps
  String get chapterTitle => t('chapter.title');
  String get chapterSubtitle => t('chapter.subtitle');
  String get shapeTitle => t('shape.title');
  String get shapeSubtitle => t('shape.subtitle');
  String get shapeArchetype => t('shape.archetype');
  String get shapeStoryWorld => t('shape.storyWorld');
  String get shapeDesiredStrength => t('shape.desiredStrength');
  String get aboutTitle => t('about.title');
  String get aboutSubtitle => t('about.subtitle');
  String get aboutPreferredName => t('about.preferredName');
  String get aboutPreferredNameHint => t('about.preferredNameHint');
  String get aboutAgeRange => t('about.ageRange');
  String get aboutAgeRangeHint => t('about.ageRangeHint');
  String get aboutNarrativeVoice => t('about.narrativeVoice');
  String get aboutNarrativeVoiceHint => t('about.narrativeVoiceHint');
  String get aboutGenerateHeroine => t('about.generateHeroine');
  String get generatingMessage => t('generating.message');
  String get generatingFailed => t('generating.failed');
  String get meetTitle => t('meet.title');
  String get meetSubtitle => t('meet.subtitle');
  String get meetSaveHeroine => t('meet.saveHeroine');
  String get meetCreateAnother => t('meet.createAnother');
  String meetRecoveryCodeSaved(String code) => t('meet.recoveryCodeSaved', {'code': code});
  String get meetRecoveryCodePending => t('meet.recoveryCodePending');
  String meetSavedToCloud(String code) => t('meet.savedToCloud', {'code': code});
  String get meetSavedLocally => t('meet.savedLocally');
  String get meetSaveFailed => t('meet.saveFailed');
  String get heroineGenerateFailed => t('heroine.generateFailed');

  // Heroine card
  String get heroineCardProfile => t('heroineCard.profile');
  String get heroineCardFirstLine => t('heroineCard.firstLine');

  // Recovery
  String get recoveryTitle => t('recovery.title');
  String get recoverySubtitle => t('recovery.subtitle');
  String get recoveryPlaceholder => t('recovery.placeholder');
  String get recoveryRestoring => t('recovery.restoring');
  String get recoveryRestoreHeroine => t('recovery.restoreHeroine');
  String get recoveryInvalidCode => t('recovery.invalidCode');
  String get recoveryCodeNotFound => t('recovery.codeNotFound');
  String get recoverySignInNotReady => t('recovery.signInNotReady');
  String get recoveryNoHeroine => t('recovery.noHeroine');
  String get recoveryServiceUnreachable => t('recovery.serviceUnreachable');
  String get recoveryVerifyFailed => t('recovery.verifyFailed');
  String get recoveryCodeTitle => t('recovery.codeTitle');
  String get recoveryCodeHint => t('recovery.codeHint');
  String get recoveryCopyCode => t('recovery.copyCode');
  String get recoveryCodeCopied => t('recovery.codeCopied');

  // Home
  String get homeWelcomeTitle => t('home.welcomeTitle');
  String get homeWelcomeSubtitle => t('home.welcomeSubtitle');
  String homeWelcomeBack(String name) => t('home.welcomeBack', {'name': name});
  String get homeContinueStory => t('home.continueStory');
  String get homeExploreGames => t('home.exploreGames');
  String get homeForYouToday => t('home.forYouToday');
  String get homeJournal => t('home.journal');
  String get homeJournalSubtitle => t('home.journalSubtitle');
  String get homeDailyReflection => t('home.dailyReflection');
  String get homeDailyReflectionSubtitle => t('home.dailyReflectionSubtitle');
  String get homeSavedHeroines => t('home.savedHeroines');
  String get homeSavedHeroinesSubtitle => t('home.savedHeroinesSubtitle');
  String get homeCoachingTip => t('home.coachingTip');
  String get homeCoachingTipFallback => t('home.coachingTipFallback');
  String get homeSeeTip => t('home.seeTip');
  String get homeContinueJourney => t('home.continueJourney');
  String homeHeroineExploring(String name, String world) =>
      t('home.heroineExploring', {'name': name, 'world': world});
  String get homeStoryCityTitle => t('home.storyCityTitle');
  String get homeStoryCityTags => t('home.storyCityTags');
  String get homeStoryParisTitle => t('home.storyParisTitle');

  // Games
  String get gamesTitle => t('games.title');
  String get gamesSubtitle => t('games.subtitle');
  String get gamesFilterConfidence => t('games.filter.confidence');
  String get gamesFilterCareer => t('games.filter.career');
  String get gamesFilterMoney => t('games.filter.money');
  String get gamesFilterGrowth => t('games.filter.growth');
  String get gamesCityDescription => t('games.cityDescription');
  String get gamesAllGames => t('games.allGames');
  String get gamesParisDescription => t('games.parisDescription');
  String get gamesSnowyTitle => t('games.snowyTitle');
  String get gamesSnowyDescription => t('games.snowyDescription');
  String get gamesMillionTitle => t('games.millionTitle');
  String get gamesMillionDescription => t('games.millionDescription');
  String get gamesTryAgain => t('games.tryAgain');
  String get gamesRecommended => t('games.recommended');
  String get gamesCalmBreak => t('games.calmBreak');
  String get gamesCalmBreakSubtitle => t('games.calmBreakSubtitle');

  // Heroine tab
  String get heroineTabEmptyTitle => t('heroineTab.emptyTitle');
  String get heroineTabEmptySubtitle => t('heroineTab.emptySubtitle');
  String get heroineTabTitle => t('heroineTab.title');
  String get heroineTabSubtitle => t('heroineTab.subtitle');
  String get heroineTabCurrentChapter => t('heroineTab.currentChapter');
  String get heroineTabChapterProgress => t('heroineTab.chapterProgress');
  String get heroineTabContinueStory => t('heroineTab.continueStory');
  String get heroineTabEditChoices => t('heroineTab.editChoices');
  String get heroineTabCustomizeHeroine => t('heroineTab.customizeHeroine');
  String get heroineTabCustomizeHeroineSubtitle => t('heroineTab.customizeHeroineSubtitle');
  String get heroinePortraitTitle => t('heroinePortrait.title');
  String get heroinePortraitSubtitle => t('heroinePortrait.subtitle');
  String get heroinePortraitGenerate => t('heroinePortrait.generate');
  String get heroinePortraitGenerating => t('heroinePortrait.generating');
  String get heroinePortraitWaitingTitle => t('heroinePortrait.waitingTitle');
  String heroinePortraitWaitingMessage(String name) =>
      t('heroinePortrait.waitingMessage', {'name': name});
  String get heroinePortraitOnceHint => t('heroinePortrait.onceHint');
  String get heroinePortraitConfirmTitle => t('heroinePortrait.confirmTitle');
  String heroinePortraitConfirmMessage(String name) => t('heroinePortrait.confirmMessage', {'name': name});
  String heroinePortraitSuccess(String name) => t('heroinePortrait.success', {'name': name});
  String get heroinePortraitFailed => t('heroinePortrait.failed');
  String get heroineTabViewProgress => t('heroineTab.viewProgress');
  String get heroineTabCreateNew => t('heroineTab.createNew');
  String get heroineTabCreateNewSubtitle => t('heroineTab.createNewSubtitle');
  String get heroineTabSavedHeroines => t('heroineTab.savedHeroines');
  String get heroineTabStoryStrengths => t('heroineTab.storyStrengths');
  String get heroineTabStoryStrengthsSubtitle => t('heroineTab.storyStrengthsSubtitle');
  String get heroineTabCuriosity => t('heroineTab.curiosity');

  // Profile
  String get profileAnonymous => t('profile.anonymous');
  String get profileSubtitle => t('profile.subtitle');
  String get profileYourProgress => t('profile.yourProgress');
  String get profileSavedHeroines => t('profile.savedHeroines');
  String get profileYourFocus => t('profile.yourFocus');
  String get profileRecentActivity => t('profile.recentActivity');
  String get profileHeroineReady => t('profile.heroineReady');
  String get profileNoActivity => t('profile.noActivity');
  String get profileAchievements => t('profile.achievements');
  String get profileFirstHeroine => t('profile.firstHeroine');
  String get profileAppSettings => t('profile.appSettings');

  // Settings
  String get settingsTitle => t('settings.title');
  String get settingsSubtitle => t('settings.subtitle');
  String get settingsNotifications => t('settings.notifications');
  String get settingsNotificationsSubtitle => t('settings.notificationsSubtitle');
  String get settingsGameReminders => t('settings.gameReminders');
  String get settingsGameRemindersSubtitle => t('settings.gameRemindersSubtitle');
  String get settingsDailyReflection => t('settings.dailyReflection');
  String get settingsDailyReflectionSubtitle => t('settings.dailyReflectionSubtitle');
  String get settingsNewReleases => t('settings.newReleases');
  String get settingsNewReleasesSubtitle => t('settings.newReleasesSubtitle');
  String get settingsPreferences => t('settings.preferences');
  String get settingsPreferencesSubtitle => t('settings.preferencesSubtitle');
  String get settingsLanguage => t('settings.language');
  String get settingsAppLanguage => t('settings.appLanguage');
  String get settingsTheme => t('settings.theme');
  String get settingsThemeValue => t('settings.themeValue');
  String get settingsStoryTone => t('settings.storyTone');
  String get settingsStoryToneValue => t('settings.storyToneValue');
  String get settingsPrivacy => t('settings.privacy');
  String get settingsPrivacySubtitle => t('settings.privacySubtitle');
  String get settingsAnonymousMode => t('settings.anonymousMode');
  String get settingsAnonymousModeSubtitle => t('settings.anonymousModeSubtitle');
  String get settingsDownloadData => t('settings.downloadData');
  String get settingsDownloadDataMessage => t('settings.downloadDataMessage');
  String get settingsDeleteData => t('settings.deleteData');
  String get settingsDeleteDataMessage => t('settings.deleteDataMessage');
  String get settingsRestartOnboarding => t('settings.restartOnboarding');
  String get settingsRestartOnboardingMessage => t('settings.restartOnboardingMessage');
  String get settingsRestartOnboardingConfirm => t('settings.restartOnboardingConfirm');
  String get settingsRestartOnboardingSuccess => t('settings.restartOnboardingSuccess');
  String get settingsResetFailed => t('settings.resetFailed');
  String get settingsAiPersonalization => t('settings.aiPersonalization');
  String get settingsAiPersonalizationSubtitle => t('settings.aiPersonalizationSubtitle');
  String get settingsPersonalizedSuggestions => t('settings.personalizedSuggestions');
  String get settingsPersonalizedSuggestionsSubtitle => t('settings.personalizedSuggestionsSubtitle');
  String get settingsSupport => t('settings.support');
  String get settingsSupportSubtitle => t('settings.supportSubtitle');
  String get settingsHelpCenter => t('settings.helpCenter');
  String get settingsContactSupport => t('settings.contactSupport');
  String get settingsPrivacyPolicy => t('settings.privacyPolicy');
  String get settingsTerms => t('settings.terms');
  String get settingsDataSecure => t('settings.dataSecure');
  String get settingsHowDataUsed => t('settings.howDataUsed');
  String get settingsDataCopied => t('settings.dataCopied');

  // Privacy / personalization transparency
  String get privacyDataTitle => t('privacy.dataTitle');
  String get privacyDataIntro => t('privacy.dataIntro');
  String get privacyDataInputsTitle => t('privacy.dataInputsTitle');
  String get privacyDataAiValueTitle => t('privacy.aiValueTitle');
  String get privacyDataAiValueBody => t('privacy.aiValueBody');
  String get privacyDataAiOverkillTitle => t('privacy.aiOverkillTitle');
  String get privacyDataAiOverkillBody => t('privacy.aiOverkillBody');
  String get privacyDataSensitiveTitle => t('privacy.sensitiveTitle');
  String get privacyDataSensitiveBody => t('privacy.sensitiveBody');
  String get privacyBadgeSentToAi => t('privacy.badgeSentToAi');
  String get privacyBadgeDeviceOnly => t('privacy.badgeDeviceOnly');
  String get privacyBadgeGreetingOnly => t('privacy.badgeGreetingOnly');
  String get aboutPrivacyTitle => t('about.privacyTitle');
  String get aboutPrivacyBody => t('about.privacyBody');
  String get aboutPrivacyLearnMore => t('about.privacyLearnMore');
  String get aboutPrivacyConsent => t('about.privacyConsent');
  String get aboutPrivacyConsentRequired => t('about.privacyConsentRequired');

  String personalizationSensitivity(PersonalizationSensitivity sensitivity) {
    return switch (sensitivity) {
      PersonalizationSensitivity.low => t('privacy.sensitivityLow'),
      PersonalizationSensitivity.medium => t('privacy.sensitivityMedium'),
    };
  }

  String personalizationFieldTitle(PersonalizationFieldId id) {
    return t('privacy.field.${id.name}.title');
  }

  String personalizationFieldWhy(PersonalizationFieldId id) {
    return t('privacy.field.${id.name}.why');
  }
  String get coachingTitle => t('coaching.title');
  String get coachingCreateHeroineFirst => t('coaching.createHeroineFirst');
  String get coachingCreateHeroineFirstSubtitle => t('coaching.createHeroineFirstSubtitle');
  String get coachingRecentConversations => t('coaching.recentConversations');
  String get coachingLoadFailed => t('coaching.loadFailed');
  String get coachingLoadFailedSubtitle => t('coaching.loadFailedSubtitle');
  String get coachingNoConversations => t('coaching.noConversations');
  String get coachingNoConversationsSubtitle => t('coaching.noConversationsSubtitle');
  String get coachingStartConversation => t('coaching.startConversation');
  String get coachingTalkWithCoach => t('coaching.talkWithCoach');
  String get coachingHubSubtitle => t('coaching.hubSubtitle');
  String get coachingYourHeroine => t('coaching.yourHeroine');
  String get coachingOpeningChat => t('coaching.openingChat');
  String coachingStartWith(String name) => t('coaching.startWith', {'name': name});
  String get coachingCustomizeHeroine => t('coaching.customizeHeroine');
  String coachingCustomizeWith(String name) => t('coaching.customizeWith', {'name': name});
  String get coachingCustomizeSubtitle => t('coaching.customizeSubtitle');
  String get coachingCustomizeHistory => t('coaching.customizeHistory');
  String coachingChatWith(String name) => t('coaching.chatWith', {'name': name});
  String get coachingTapToContinue => t('coaching.tapToContinue');
  String get coachingReflecting => t('coaching.reflecting');
  String get coachingInputPlaceholder => t('coaching.inputPlaceholder');
  String get coachingPrivateSpace => t('coaching.privateSpace');
  String get coachingLoadingConversation => t('coaching.loadingConversation');
  String get coachingChatUnavailable => t('coaching.chatUnavailable');
  String get coachingBackToCoaching => t('coaching.backToCoaching');
  String get coachingAllConversations => t('coaching.allConversations');
  String get coachingNewConversation => t('coaching.newConversation');
  String get coachingConversationNotFound => t('coaching.conversationNotFound');
  String get coachingLoadConversationFailed => t('coaching.loadConversationFailed');
  String get coachingHeroineNotFound => t('coaching.heroineNotFound');
  String get coachingSendFailed => t('coaching.sendFailed');
  String get coachingErrorEmptyReply => t('coaching.errorEmptyReply');
  String get coachingErrorNotConfigured => t('coaching.errorNotConfigured');
  String get coachingErrorLimit => t('coaching.errorLimit');
  String get coachingErrorUnavailable => t('coaching.errorUnavailable');
  String get coachingErrorGeneric => t('coaching.errorGeneric');

  String heroineEditTitle(String name) => t('heroineEdit.title', {'name': name});
  String get heroineEditSubtitle => t('heroineEdit.subtitle');
  String get heroineEditInputPlaceholder => t('heroineEdit.inputPlaceholder');
  String get heroineEditNewSession => t('heroineEdit.newSession');
  String heroineEditPatchReady(String fields) => t('heroineEdit.patchReady', {'fields': fields});
  String get heroineEditApplyTitle => t('heroineEdit.applyTitle');
  String heroineEditApplyMessage(String fields) => t('heroineEdit.applyMessage', {'fields': fields});
  String get heroineEditApplyConfirm => t('heroineEdit.applyConfirm');
  String get heroineEditApplied => t('heroineEdit.applied');
  String get heroineEditApplyFailed => t('heroineEdit.applyFailed');
  String get heroineEditSnapshotTitle => t('heroineEdit.snapshotTitle');
  String heroineEditSnapshotCurrent(String name) => t('heroineEdit.snapshotCurrent', {'name': name});
  String heroineEditSnapshotPending(String name) => t('heroineEdit.snapshotPending', {'name': name});
  String heroineEditSnapshotFields(String fields) => t('heroineEdit.snapshotFields', {'fields': fields});
  String get heroineEditSaveFromReply => t('heroineEdit.saveFromReply');
  String get heroineEditNoChangesDetected => t('heroineEdit.noChangesDetected');

  // Placeholder
  String placeholderComingSoonBody(String title) => t('placeholder.comingSoonBody', {'title': title});
  String get placeholderJournal => t('placeholder.journal');
  String get placeholderDailyReflection => t('placeholder.dailyReflection');
  String get placeholderChapter2 => t('placeholder.chapter2');

  // Story card
  String get storyCardFeatured => t('storyCard.featured');

  // Auth
  String get authAnonymousDisabled => t('auth.anonymousDisabled');
  String get authNoNetwork => t('auth.noNetwork');
  String get authInitializing => t('auth.initializing');
  String get authNotReady => t('auth.notReady');

  // Story flow
  String storyBeginChapter(String name) => t('story.beginChapter', {'name': name});
  String get storyBeginFirstChapter => t('story.beginFirstChapter');
  String get storyCityDescription => t('story.cityDescription');
  String storyChapterOf(int n) => t('story.chapterOf', {'n': '$n'});
  String get storyTheStation => t('story.theStation');
  String get storyStartChapter => t('story.startChapter');
  String get storyStoryMap => t('story.storyMap');
  String get storyWhatToExpect => t('story.whatToExpect');
  String get storyChoicesCount => t('story.choicesCount');
  String get storyChoicesSubtitle => t('story.choicesSubtitle');
  String get storyReflectionExercise => t('story.reflectionExercise');
  String get storyReflectionExerciseSubtitle => t('story.reflectionExerciseSubtitle');
  String get storySavedAutomatically => t('story.savedAutomatically');
  String get storySavedAutomaticallySubtitle => t('story.savedAutomaticallySubtitle');
  String get storyUpcomingChapters => t('story.upcomingChapters');
  String storyChapterN(int n) => t('story.chapterN', {'n': '$n'});
  String get storyTheCafe => t('story.theCafe');
  String get storyTheCrossroads => t('story.theCrossroads');
  String get storyTheHorizon => t('story.theHorizon');
  String storyStationNarrative(String name) => t('story.stationNarrative', {'name': name});
  String get storyStationNote => t('story.stationNote');
  String storyWhatDoesFirst(String name) => t('story.whatDoesFirst', {'name': name});
  String get storyChoiceNewPaths => t('story.choice.newPaths');
  String get storyChoiceCafe => t('story.choice.cafe');
  String get storyChoicePlan => t('story.choice.plan');
  String get storyChoicesShapeScene => t('story.choicesShapeScene');
  String get storyCafeTitle => t('story.cafeTitle');
  String storyCafeNarrative(String name) => t('story.cafeNarrative', {'name': name});
  String get storyReflection => t('story.reflection');
  String storyWhichSentence(String name) => t('story.whichSentence', {'name': name});
  String get storyReflectionOpt1 => t('story.reflectionOpt1');
  String get storyReflectionOpt2 => t('story.reflectionOpt2');
  String get storyReflectionOpt3 => t('story.reflectionOpt3');
  String get storyWriteOwn => t('story.writeOwn');
  String get storyWriteOwnHint => t('story.writeOwnHint');
  String get storySaveReflection => t('story.saveReflection');
  String get storyWriteSentenceRequired => t('story.writeSentenceRequired');
  String get storyChapterComplete => t('story.chapterComplete');
  String storyFirstHonestStep(String name) => t('story.firstHonestStep', {'name': name});
  String get storyInsight => t('story.insight');
  String get storyStrengthsUnlocked => t('story.strengthsUnlocked');
  String get storyStrengthClarity => t('story.strength.clarity');
  String get storyStrengthCourage => t('story.strength.courage');
  String get storyStrengthCuriosity => t('story.strength.curiosity');
  String get storySavedReflection => t('story.savedReflection');
  String get storyContinueChapter2 => t('story.continueChapter2');
  String get storyReturnToGames => t('story.returnToGames');
  String get storyReflectionFallback => t('story.reflectionFallback');

  // Enum labels
  String ageRangeLabel(AgeRange range) => t('enum.age.${range.value}');
  String narrativeVoiceLabel(NarrativeVoice voice) => t('enum.voice.${voice.value}');
  String lifeAreaTitle(LifeArea area) => t('enum.life.${area.value}.title');
  String lifeAreaDescription(LifeArea area) => t('enum.life.${area.value}.desc');
  String currentStateLabel(CurrentState state) => t('enum.state.${state.value}');
  String archetypeTitle(Archetype archetype) => t('enum.arch.${archetype.value}.title');
  String archetypeShapeSubtitle(Archetype archetype) => t('enum.arch.${archetype.value}.shape');
  String storyWorldTitle(StoryWorld world) => t('enum.world.${world.value}');
  String desiredStrengthLabel(DesiredStrength strength) => t('enum.strength.${strength.value}');

  List<String> heroineTraits({
    required Archetype archetype,
    required DesiredStrength strength,
    required LifeArea area,
  }) =>
      [
        t('enum.trait.arch.${archetype.value}'),
        t('enum.trait.strength.${strength.value}'),
        t('enum.trait.area.${area.value}'),
      ];

  String coachingErrorMessage(String raw) {
    if (raw.contains('empty reply')) return coachingErrorEmptyReply;
    if (raw.contains('not configured')) return coachingErrorNotConfigured;
    if (raw.contains('limit reached')) return coachingErrorLimit;
    if (raw.contains('unavailable')) return coachingErrorUnavailable;
    if (raw.contains('Could not reach your coach')) return coachingErrorGeneric;
    return raw;
  }

  /// Map coaching / generation error codes to localized strings.
  String heroineErrorMessage(String? codeOrMessage) {
    if (codeOrMessage == null || codeOrMessage.isEmpty) return generatingFailed;
    if (codeOrMessage == 'heroine_generate_failed') return heroineGenerateFailed;
    return codeOrMessage;
  }
}
