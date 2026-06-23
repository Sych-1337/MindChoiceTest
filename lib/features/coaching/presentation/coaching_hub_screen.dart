import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_empty_state.dart';
import 'package:mind_choices_app/core/widgets/app_loading.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';
import 'package:mind_choices_app/features/coaching/presentation/coaching_providers.dart';
import 'package:mind_choices_app/features/coaching/presentation/widgets/coaching_widgets.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/coaching/presentation/heroine_edit_chat_actions.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';

class CoachingHubScreen extends ConsumerStatefulWidget {
  const CoachingHubScreen({super.key});

  @override
  ConsumerState<CoachingHubScreen> createState() => _CoachingHubScreenState();
}

class _CoachingHubScreenState extends ConsumerState<CoachingHubScreen> {
  String? _selectedHeroineId;
  bool _starting = false;
  bool _startingCustomize = false;

  List<Heroine> _availableHeroines() {
    final active = ref.read(activeHeroineProvider);
    final saved = ref.read(savedHeroinesProvider);
    final byId = <String, Heroine>{};
    if (active != null) byId[active.id] = active;
    for (final heroine in saved) {
      byId[heroine.id] = heroine;
    }
    return byId.values.toList();
  }

  Heroine? _selectedHeroine(List<Heroine> heroines) {
    if (heroines.isEmpty) return null;
    final id = _selectedHeroineId ?? heroines.first.id;
    return heroines.firstWhere((h) => h.id == id, orElse: () => heroines.first);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final heroines = _availableHeroines();
      if (heroines.isNotEmpty && _selectedHeroineId == null) {
        setState(() => _selectedHeroineId = heroines.first.id);
      }
    });
  }

  Future<void> _startNewChat() async {
    final heroines = _availableHeroines();
    final heroine = _selectedHeroine(heroines);
    if (heroine == null) return;

    setState(() => _starting = true);
    try {
      final session = await ref.read(coachingChatRepositoryProvider).createChat(heroine);
      if (!mounted) return;
      ref.invalidate(coachingChatListProvider);
      context.push('/coaching/chat/${session.summary.id}');
    } finally {
      if (mounted) setState(() => _starting = false);
    }
  }

  Future<void> _startCustomizeChat() async {
    final heroines = _availableHeroines();
    final heroine = _selectedHeroine(heroines);
    if (heroine == null) return;

    setState(() => _startingCustomize = true);
    try {
      await startHeroineEditChat(context, ref, heroine);
    } finally {
      if (mounted) setState(() => _startingCustomize = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final heroines = _availableHeroines();
    final chatsAsync = ref.watch(coachingChatListProvider);

    if (heroines.isEmpty) {
      return AppScaffold(
        title: s.coachingTitle,
        showBackButton: true,
        body: AppEmptyState(
          title: s.coachingCreateHeroineFirst,
          message: s.coachingCreateHeroineFirstSubtitle,
          actionLabel: s.welcomeCreateHeroine,
          onAction: () => context.go('/welcome'),
        ),
      );
    }

    _selectedHeroineId ??= heroines.first.id;
    final selected = _selectedHeroine(heroines)!;

    return CoachingScreenShell(
      title: s.coachingTitle,
      backTooltip: s.commonBack,
      onBack: () => context.pop(),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: CoachingHubIntro(strings: s)),
          SliverToBoxAdapter(
            child: CoachingHeroinePicker(
              strings: s,
              heroines: heroines,
              selectedId: _selectedHeroineId,
              onSelected: (id) => setState(() => _selectedHeroineId = id),
            ),
          ),
          SliverToBoxAdapter(
            child: CoachingStartCard(
              strings: s,
              heroineName: selected.heroineName,
              isLoading: _starting,
              onStart: _starting ? null : _startNewChat,
            ),
          ),
          SliverToBoxAdapter(
            child: CoachingCustomizeCard(
              strings: s,
              heroineName: selected.heroineName,
              isLoading: _startingCustomize,
              onStart: (_startingCustomize || _starting) ? null : _startCustomizeChat,
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.pageHorizontal,
              AppSpacing.section,
              AppSpacing.pageHorizontal,
              AppSpacing.sm,
            ),
            sliver: SliverToBoxAdapter(
              child: Text(s.coachingRecentConversations, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
          chatsAsync.when(
            loading: () => const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(child: SparkleLoading()),
            ),
            error: (error, stack) => SliverFillRemaining(
              hasScrollBody: false,
              child: AppEmptyState(
                title: s.coachingLoadFailed,
                message: s.coachingLoadFailedSubtitle,
                actionLabel: s.commonRetry,
                onAction: () => ref.invalidate(coachingChatListProvider),
              ),
            ),
            data: (chats) {
              if (chats.isEmpty) {
                return SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.pageHorizontal),
                  sliver: SliverToBoxAdapter(
                    child: AppEmptyState(
                      title: s.coachingNoConversations,
                      message: s.coachingNoConversationsSubtitle,
                      actionLabel: s.coachingStartConversation,
                      onAction: _starting ? null : _startNewChat,
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.md,
                  AppSpacing.pageHorizontal,
                  AppSpacing.section,
                ),
                sliver: SliverList.separated(
                  itemCount: chats.length,
                  separatorBuilder: (context, index) => const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final chat = chats[index];
                    final date = chat.updatedAt ?? chat.createdAt;
                    final dateLabel = date != null ? DateFormat.MMMd().format(date) : '';
                    return CoachingHistoryTile(
                      strings: s,
                      chat: chat,
                      dateLabel: dateLabel,
                      onTap: () => context.push('/coaching/chat/${chat.id}'),
                    );
                  },
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
