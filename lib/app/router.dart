import 'package:flutter/material.dart';
import 'package:flutter_floating_bottom_bar/flutter_floating_bottom_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/app/navigation/app_page_transitions.dart';
import 'package:mind_choices_app/app/theme/app_bottom_bar_theme.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/core/widgets/app_bottom_navigation.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_screen.dart';
import 'package:mind_choices_app/features/coaching/presentation/coaching_hub_screen.dart';
import 'package:mind_choices_app/features/coaching/presentation/coaching_chat_screen.dart';
import 'package:mind_choices_app/features/games/presentation/games_screen.dart';
import 'package:mind_choices_app/features/home/presentation/home_screen.dart';
import 'package:mind_choices_app/features/home/presentation/placeholder_feature_screen.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/about_you_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/current_chapter_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/language_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/meet_heroine_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/shape_heroine_screen.dart';
import 'package:mind_choices_app/features/onboarding/presentation/welcome_screen.dart';
import 'package:mind_choices_app/features/profile/presentation/profile_screen.dart';
import 'package:mind_choices_app/features/privacy/presentation/privacy_data_screen.dart';
import 'package:mind_choices_app/features/settings/presentation/settings_screen.dart';
import 'package:mind_choices_app/features/stories/presentation/story_complete_screen.dart';
import 'package:mind_choices_app/features/stories/presentation/story_intro_screen.dart';
import 'package:mind_choices_app/features/stories/presentation/story_reflection_screen.dart';
import 'package:mind_choices_app/features/stories/presentation/story_station_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorHomeKey = GlobalKey<NavigatorState>(debugLabel: 'home');
final _shellNavigatorGamesKey = GlobalKey<NavigatorState>(debugLabel: 'games');
final _shellNavigatorHeroineKey = GlobalKey<NavigatorState>(debugLabel: 'heroine');
final _shellNavigatorProfileKey = GlobalKey<NavigatorState>(debugLabel: 'profile');

GoRouter createRouter() {
  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/bootstrap',
    routes: [
      GoRoute(
        path: '/bootstrap',
        pageBuilder: (context, state) {
          final generation = state.uri.queryParameters['g'] ?? '0';
          return AppPageTransitions.root(
            state: state,
            child: BootstrapScreen(key: ValueKey(generation)),
          );
        },
      ),
      GoRoute(
        path: '/welcome',
        pageBuilder: (context, state) => AppPageTransitions.welcome(
          state: state,
          child: const WelcomeScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/language',
        pageBuilder: (context, state) => AppPageTransitions.onboarding(
          state: state,
          child: const LanguageScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/about',
        pageBuilder: (context, state) => AppPageTransitions.onboarding(
          state: state,
          child: const AboutYouScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/chapter',
        pageBuilder: (context, state) => AppPageTransitions.onboarding(
          state: state,
          child: const CurrentChapterScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/shape',
        pageBuilder: (context, state) => AppPageTransitions.onboarding(
          state: state,
          child: const ShapeHeroineScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/generating',
        pageBuilder: (context, state) => AppPageTransitions.onboardingReveal(
          state: state,
          child: const GeneratingScreen(),
        ),
      ),
      GoRoute(
        path: '/onboarding/meet',
        pageBuilder: (context, state) => AppPageTransitions.onboardingReveal(
          state: state,
          child: const MeetHeroineScreen(),
        ),
      ),
      GoRoute(
        path: '/settings',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: const SettingsScreen(),
        ),
        routes: [
          GoRoute(
            path: 'privacy-data',
            pageBuilder: (context, state) => AppPageTransitions.modal(
              state: state,
              child: const PrivacyDataScreen(),
            ),
          ),
        ],
      ),
      GoRoute(
        path: '/story/city-of-new-directions',
        pageBuilder: (context, state) => AppPageTransitions.story(
          state: state,
          child: const StoryIntroScreen(),
        ),
      ),
      GoRoute(
        path: '/story/scene/station',
        pageBuilder: (context, state) => AppPageTransitions.story(
          state: state,
          child: const StoryStationScreen(),
        ),
      ),
      GoRoute(
        path: '/story/reflection/cafe',
        pageBuilder: (context, state) => AppPageTransitions.story(
          state: state,
          child: const StoryReflectionScreen(),
        ),
      ),
      GoRoute(
        path: '/story/complete',
        pageBuilder: (context, state) => AppPageTransitions.story(
          state: state,
          child: const StoryCompleteScreen(),
        ),
      ),
      GoRoute(
        path: '/coaching',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: const CoachingHubScreen(),
        ),
      ),
      GoRoute(
        path: '/coaching/chat/:chatId',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: CoachingChatScreen(chatId: state.pathParameters['chatId']!),
        ),
      ),
      GoRoute(
        path: '/placeholder/journal',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: const PlaceholderFeatureScreen(kind: PlaceholderFeatureKind.journal),
        ),
      ),
      GoRoute(
        path: '/placeholder/reflection',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: const PlaceholderFeatureScreen(kind: PlaceholderFeatureKind.dailyReflection),
        ),
      ),
      GoRoute(
        path: '/placeholder/chapter-2',
        pageBuilder: (context, state) => AppPageTransitions.modal(
          state: state,
          child: const PlaceholderFeatureScreen(kind: PlaceholderFeatureKind.chapter2),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => MainShell(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHomeKey,
            routes: [
              GoRoute(
                path: '/home',
                pageBuilder: (context, state) => AppPageTransitions.root(
                  state: state,
                  child: const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorGamesKey,
            routes: [
              GoRoute(
                path: '/games',
                pageBuilder: (context, state) => AppPageTransitions.root(
                  state: state,
                  child: const GamesScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorHeroineKey,
            routes: [
              GoRoute(
                path: '/heroine',
                pageBuilder: (context, state) => AppPageTransitions.root(
                  state: state,
                  child: const HeroineScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            navigatorKey: _shellNavigatorProfileKey,
            routes: [
              GoRoute(
                path: '/profile',
                pageBuilder: (context, state) => AppPageTransitions.root(
                  state: state,
                  child: const ProfileScreen(),
                ),
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class MainShell extends ConsumerWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: BottomBar(
        layout: AppBottomBarTheme.layout(context),
        motion: AppBottomBarTheme.motion,
        scrollBehavior: AppBottomBarTheme.scrollBehavior,
        theme: AppBottomBarTheme.themeData(),
        showIcon: true,
        icon: (width, height) => const Icon(
          Icons.keyboard_arrow_up_rounded,
          color: AppColors.surface,
          size: 26,
        ),
        iconTooltip: s.navBackToTop,
        body: navigationShell,
        child: AppBottomNavigation(
          currentIndex: navigationShell.currentIndex,
          onTap: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
        ),
      ),
    );
  }
}
