import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/widgets/app_empty_state.dart';
import 'package:mind_choices_app/core/widgets/app_loading.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_dialog.dart';
import 'package:mind_choices_app/features/coaching/data/coaching_chat_prompt.dart';
import 'package:mind_choices_app/features/coaching/data/heroine_edit_chat_prompt.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_kind.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_service.dart';
import 'package:mind_choices_app/features/coaching/presentation/coaching_providers.dart';
import 'package:mind_choices_app/features/coaching/presentation/widgets/coaching_widgets.dart';
import 'package:mind_choices_app/features/coaching/presentation/widgets/heroine_edit_widgets.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_persistence.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_edit_patch.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';
import 'package:uuid/uuid.dart';

class CoachingChatScreen extends ConsumerStatefulWidget {
  const CoachingChatScreen({super.key, required this.chatId});

  final String chatId;

  @override
  ConsumerState<CoachingChatScreen> createState() => _CoachingChatScreenState();
}

class _CoachingChatScreenState extends ConsumerState<CoachingChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<CoachingMessage> _messages = [];
  CoachingChatSummary? _summary;
  HeroineEditPatch? _pendingPatch;
  bool _loading = true;
  bool _sending = false;
  bool _applying = false;
  bool _bootstrapped = false;
  bool _startingNew = false;
  bool _snapshotExpanded = false;
  String? _applyingMessageId;
  String? _error;

  CoachingChatKind get _kind => _summary?.kind ?? CoachingChatKind.coaching;

  bool get _isEditMode => _kind.isHeroineEdit;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Heroine? _findHeroine(String heroineId) {
    final active = ref.read(activeHeroineProvider);
    if (active?.id == heroineId) return active;
    for (final heroine in ref.read(savedHeroinesProvider)) {
      if (heroine.id == heroineId) return heroine;
    }
    return active;
  }

  Future<void> _load() async {
    final s = ref.read(appStringsProvider);
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final session = await ref.read(coachingChatRepositoryProvider).getSession(widget.chatId);
      if (!mounted) return;
      if (session == null) {
        setState(() {
          _loading = false;
          _error = s.coachingConversationNotFound;
        });
        return;
      }

      setState(() {
        _summary = session.summary;
        _messages = session.messages;
        _loading = false;
        _pendingPatch = _latestPatch(session.messages);
      });

      if (!_bootstrapped && _messages.isEmpty) {
        _bootstrapped = true;
        await _sendOpeningCoachMessage();
      } else {
        _scrollToBottom();
      }
    } catch (_) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      setState(() {
        _loading = false;
        _error = s.coachingLoadConversationFailed;
      });
    }
  }

  HeroineEditPatch? _latestPatch(List<CoachingMessage> messages) {
    for (final message in messages.reversed) {
      if (message.isUser) continue;
      final patch = HeroineEditPatch.tryParse(message.content);
      if (patch != null && !patch.isEmpty) return patch;
    }
    return null;
  }

  bool _showSaveOnMessage(int index) {
    if (!_isEditMode || _messages[index].isUser) return false;
    return _messages.take(index).any((message) => message.isUser);
  }

  Future<void> _sendOpeningCoachMessage() async {
    final heroine = _summary == null ? null : _findHeroine(_summary!.heroineId);
    if (heroine == null) return;

    setState(() => _sending = true);
    try {
      final language = ref.read(appLanguageProvider);
      final opening = _isEditMode
          ? HeroineEditChatPrompt.openingUserMessage(language)
          : CoachingChatPrompt.openingUserMessage(language);
      final reply = await ref.read(coachingChatServiceProvider).generateReply(
            heroine: heroine,
            history: const [],
            userMessage: opening,
            language: language,
            kind: _kind,
          );
      await _persistAssistantMessage(reply);
    } on CoachingChatException catch (error) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.coachingErrorMessage(error.message),
        confirmLabel: s.commonOk,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _startNewChat() async {
    final heroine = _summary == null ? null : _findHeroine(_summary!.heroineId);
    if (heroine == null || _startingNew) return;

    setState(() => _startingNew = true);
    try {
      final session = _isEditMode
          ? await ref.read(coachingChatRepositoryProvider).createEditChat(heroine)
          : await ref.read(coachingChatRepositoryProvider).createChat(heroine);
      if (!mounted) return;
      ref.invalidate(coachingChatListProvider);
      context.replace('/coaching/chat/${session.summary.id}');
    } finally {
      if (mounted) setState(() => _startingNew = false);
    }
  }

  Future<void> _sendUserMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending || _summary == null) return;

    final heroine = _findHeroine(_summary!.heroineId);
    if (heroine == null) {
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.coachingHeroineNotFound,
        confirmLabel: s.commonOk,
      );
      return;
    }

    final userMessage = CoachingMessage(
      id: const Uuid().v4(),
      role: CoachingMessageRole.user,
      content: text,
      createdAt: DateTime.now(),
    );

    setState(() {
      _messages = [..._messages, userMessage];
      _sending = true;
      _pendingPatch = null;
    });
    _controller.clear();
    _scrollToBottom();

    try {
      await ref.read(coachingChatRepositoryProvider).appendMessage(
            chatId: widget.chatId,
            message: userMessage,
            preview: text,
          );

      final language = ref.read(appLanguageProvider);
      final reply = await ref.read(coachingChatServiceProvider).generateReply(
            heroine: heroine,
            history: _messages.where((m) => m.id != userMessage.id).toList(),
            userMessage: text,
            language: language,
            kind: _kind,
          );

      await _persistAssistantMessage(reply);
      ref.invalidate(coachingChatListProvider);
    } on CoachingChatException catch (error) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.coachingErrorMessage(error.message),
        confirmLabel: s.commonOk,
      );
    } catch (_) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.coachingSendFailed,
        confirmLabel: s.commonOk,
      );
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _rewriteFromMessage(int messageIndex) async {
    final heroine = _summary == null ? null : _findHeroine(_summary!.heroineId);
    if (heroine == null || _applying || messageIndex < 0 || messageIndex >= _messages.length) {
      return;
    }

    final message = _messages[messageIndex];
    final inlinePatch = HeroineEditPatch.tryParse(message.content);
    if (inlinePatch != null && !inlinePatch.isEmpty) {
      setState(() => _pendingPatch = inlinePatch);
      await _applyPatch(inlinePatch);
      return;
    }

    final messagesUpTo = _messages.sublist(0, messageIndex + 1);
    setState(() => _applyingMessageId = message.id);
    try {
      final patch = await ref.read(heroineEditRewriteServiceProvider).synthesizePatch(
            heroine: heroine,
            messages: messagesUpTo,
            language: ref.read(appLanguageProvider),
          );
      if (!mounted) return;
      if (patch == null || patch.isEmpty) {
        final s = ref.read(appStringsProvider);
        await AppDialog.showWarning(
          context,
          title: s.commonNotice,
          message: s.heroineEditNoChangesDetected,
          confirmLabel: s.commonOk,
        );
        return;
      }
      setState(() => _pendingPatch = patch);
      await _applyPatch(patch);
    } on CoachingChatException catch (error) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.coachingErrorMessage(error.message),
        confirmLabel: s.commonOk,
      );
    } catch (_) {
      if (!mounted) return;
      final s = ref.read(appStringsProvider);
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.heroineEditApplyFailed,
        confirmLabel: s.commonOk,
      );
    } finally {
      if (mounted) setState(() => _applyingMessageId = null);
    }
  }

  Future<void> _applyPendingPatch() async {
    final patch = _pendingPatch;
    if (patch == null || patch.isEmpty) return;
    await _applyPatch(patch);
  }

  Future<void> _applyPatch(HeroineEditPatch patch) async {
    final heroine = _summary == null ? null : _findHeroine(_summary!.heroineId);
    if (patch.isEmpty || heroine == null || _applying) return;

    final s = ref.read(appStringsProvider);
    final confirmed = await AppDialog.showConfirm(
      context,
      title: s.heroineEditApplyTitle,
      message: s.heroineEditApplyMessage(patch.changedFieldLabels().join(', ')),
      confirmLabel: s.heroineEditApplyConfirm,
      cancelLabel: s.commonCancel,
      kind: AppDialogKind.info,
    );
    if (!confirmed || !mounted) return;

    setState(() => _applying = true);
    try {
      final updated = patch.apply(heroine).copyWith(
            customizationCompletedAt: DateTime.now(),
          );
      await persistActiveHeroine(ref, updated);
      if (!mounted) return;
      setState(() {
        _pendingPatch = null;
        if (_summary != null) {
          _summary = CoachingChatSummary(
            id: _summary!.id,
            heroineId: _summary!.heroineId,
            heroineName: updated.heroineName,
            title: _summary!.title,
            preview: _summary!.preview,
            createdAt: _summary!.createdAt,
            updatedAt: _summary!.updatedAt,
            kind: _summary!.kind,
          );
        }
      });
      await AppDialog.showSuccess(
        context,
        title: s.commonSuccess,
        message: s.heroineEditApplied,
        confirmLabel: s.commonOk,
      );
    } catch (_) {
      if (!mounted) return;
      await AppDialog.showError(
        context,
        title: s.commonErrorTitle,
        message: s.heroineEditApplyFailed,
        confirmLabel: s.commonOk,
      );
    } finally {
      if (mounted) setState(() => _applying = false);
    }
  }

  Future<void> _persistAssistantMessage(String reply) async {
    final message = CoachingMessage(
      id: const Uuid().v4(),
      role: CoachingMessageRole.assistant,
      content: reply,
      createdAt: DateTime.now(),
    );

    await ref.read(coachingChatRepositoryProvider).appendMessage(
          chatId: widget.chatId,
          message: message,
          preview: HeroineEditPatch.stripFromDisplay(reply),
        );

    if (!mounted) return;
    setState(() {
      _messages = [..._messages, message];
      if (_isEditMode) {
        _pendingPatch = HeroineEditPatch.tryParse(reply) ?? _pendingPatch;
      }
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final heroine = _summary == null ? null : _findHeroine(_summary!.heroineId);
    final heroineName = _summary?.heroineName ?? s.coachingTitle;
    final title = _isEditMode ? s.heroineEditTitle(heroineName) : heroineName;
    final subtitle = _isEditMode ? s.heroineEditSubtitle : s.coachingPrivateSpace;

    if (_loading) {
      return CoachingScreenShell(
        title: title,
        subtitle: s.coachingLoadingConversation,
        backTooltip: s.commonBack,
        onBack: () => context.pop(),
        body: const Center(child: SparkleLoading()),
      );
    }

    if (_error != null) {
      return CoachingScreenShell(
        title: s.coachingTitle,
        backTooltip: s.commonBack,
        onBack: () => context.pop(),
        body: AppEmptyState(
          title: s.coachingChatUnavailable,
          message: _error!,
          actionLabel: s.coachingBackToCoaching,
          onAction: () => context.go('/coaching'),
        ),
      );
    }

    return CoachingScreenShell(
      title: title,
      subtitle: subtitle,
      backTooltip: s.commonBack,
      onBack: () => context.pop(),
      actions: [
        if (_isEditMode)
          IconButton(
            tooltip: s.heroineEditSnapshotTitle,
            onPressed: () => setState(() => _snapshotExpanded = !_snapshotExpanded),
            icon: Icon(
              _snapshotExpanded ? Icons.visibility_off_outlined : Icons.visibility_outlined,
              color: AppColors.navy,
            ),
          ),
        IconButton(
          tooltip: s.coachingAllConversations,
          onPressed: () => context.push('/coaching'),
          icon: const Icon(Icons.history_rounded, color: AppColors.navy),
        ),
        IconButton(
          tooltip: _isEditMode ? s.heroineEditNewSession : s.coachingNewConversation,
          onPressed: _startingNew ? null : _startNewChat,
          icon: _startingNew
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.add_comment_outlined, color: AppColors.navy),
        ),
      ],
      bottom: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isEditMode && _pendingPatch != null && !_pendingPatch!.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.md,
                AppSpacing.pageHorizontal,
                AppSpacing.sm,
              ),
              child: _EditPatchBanner(
                strings: s,
                fields: _pendingPatch!.changedFieldLabels(),
                isApplying: _applying,
                onApply: _applyPendingPatch,
              ),
            ),
          CoachingInputBar(
            strings: s,
            controller: _controller,
            isSending: _sending,
            onSend: _sendUserMessage,
            placeholder: _isEditMode ? s.heroineEditInputPlaceholder : null,
          ),
        ],
      ),
      body: Column(
        children: [
          if (_isEditMode && heroine != null)
            if (_snapshotExpanded)
              Flexible(
                flex: 2,
                child: HeroineEditSnapshotPanel(
                  strings: s,
                  heroine: heroine,
                  pendingPatch: _pendingPatch,
                  expanded: true,
                  onToggle: () => setState(() => _snapshotExpanded = false),
                ),
              )
            else
              HeroineEditSnapshotPanel(
                strings: s,
                heroine: heroine,
                pendingPatch: _pendingPatch,
                expanded: false,
                onToggle: () => setState(() => _snapshotExpanded = true),
              ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.pageHorizontal,
                AppSpacing.md,
                AppSpacing.pageHorizontal,
                AppSpacing.lg,
              ),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, index) {
                if (_sending && index == _messages.length) {
                  return CoachingTypingIndicator(strings: s);
                }

                final message = _messages[index];
                final display = _isEditMode && !message.isUser
                    ? HeroineEditPatch.stripFromDisplay(message.content)
                    : message.content;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CoachingMessageBubble(
                      strings: s,
                      message: message,
                      displayContent: display,
                    ),
                    if (_showSaveOnMessage(index))
                      HeroineEditSaveAction(
                        label: s.heroineEditSaveFromReply,
                        isLoading: _applyingMessageId == message.id,
                        onPressed: (_applying || _sending) ? null : () => _rewriteFromMessage(index),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _EditPatchBanner extends StatelessWidget {
  const _EditPatchBanner({
    required this.strings,
    required this.fields,
    required this.isApplying,
    required this.onApply,
  });

  final AppStrings strings;
  final List<String> fields;
  final bool isApplying;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.blush,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.magenta.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            strings.heroineEditPatchReady(fields.join(', ')),
            style: Theme.of(context).textTheme.bodySmall?.copyWith(height: 1.4),
          ),
          const SizedBox(height: AppSpacing.sm),
          AppPrimaryButton(
            label: isApplying ? strings.commonSaving : strings.heroineEditApplyConfirm,
            onPressed: isApplying ? null : onApply,
          ),
        ],
      ),
    );
  }
}
