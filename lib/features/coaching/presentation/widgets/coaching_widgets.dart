import 'package:flutter/material.dart';
import 'package:mind_choices_app/app/theme/app_colors.dart';
import 'package:mind_choices_app/app/theme/app_radius.dart';
import 'package:mind_choices_app/app/theme/app_spacing.dart';
import 'package:mind_choices_app/core/l10n/app_strings.dart';
import 'package:mind_choices_app/core/widgets/app_buttons.dart';
import 'package:mind_choices_app/core/widgets/app_page_background.dart';
import 'package:mind_choices_app/core/widgets/app_tag.dart';
import 'package:mind_choices_app/features/coaching/domain/coaching_chat_models.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class CoachingScreenShell extends StatelessWidget {
  const CoachingScreenShell({
    super.key,
    required this.title,
    this.subtitle,
    required this.onBack,
    this.actions = const [],
    required this.body,
    this.bottom,
    this.backTooltip = 'Back',
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final List<Widget> actions;
  final Widget body;
  final Widget? bottom;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AppPageBackground(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _CoachingAppBar(
                title: title,
                subtitle: subtitle,
                onBack: onBack,
                actions: actions,
                backTooltip: backTooltip,
              ),
              Expanded(child: body),
              if (bottom != null)
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    border: const Border(top: BorderSide(color: AppColors.border)),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cardShadow.withValues(alpha: 0.08),
                        blurRadius: 12,
                        offset: const Offset(0, -4),
                      ),
                    ],
                  ),
                  child: SafeArea(top: false, child: bottom!),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CoachingAppBar extends StatelessWidget {
  const _CoachingAppBar({
    required this.title,
    this.subtitle,
    required this.onBack,
    required this.actions,
    required this.backTooltip,
  });

  final String title;
  final String? subtitle;
  final VoidCallback onBack;
  final List<Widget> actions;
  final String backTooltip;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 8, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: backTooltip,
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20, color: AppColors.navy),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy,
                      ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Row(mainAxisSize: MainAxisSize.min, children: actions),
        ],
      ),
    );
  }
}

class CoachingHubIntro extends StatelessWidget {
  const CoachingHubIntro({super.key, required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.md, AppSpacing.pageHorizontal, 0),
      child: AppSurfaceCard(
        backgroundColor: AppColors.blush.withValues(alpha: 0.55),
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(color: AppColors.surface, shape: BoxShape.circle),
              child: const Icon(Icons.psychology_alt_outlined, color: AppColors.magenta, size: 22),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.coachingTalkWithCoach, style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 4),
                  Text(
                    strings.coachingHubSubtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary, height: 1.4),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoachingHeroinePicker extends StatelessWidget {
  const CoachingHeroinePicker({
    super.key,
    required this.strings,
    required this.heroines,
    required this.selectedId,
    required this.onSelected,
  });

  final AppStrings strings;
  final List<Heroine> heroines;
  final String? selectedId;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.lg, AppSpacing.pageHorizontal, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.coachingYourHeroine,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (heroines.length == 1)
            _HeroineOptionCard(strings: strings, heroine: heroines.first, selected: true, onTap: () {})
          else
            SizedBox(
              height: 108,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: heroines.length,
                separatorBuilder: (context, index) => const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final heroine = heroines[index];
                  return SizedBox(
                    width: 220,
                    child: _HeroineOptionCard(
                      strings: strings,
                      heroine: heroine,
                      selected: heroine.id == selectedId,
                      onTap: () => onSelected(heroine.id),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroineOptionCard extends StatelessWidget {
  const _HeroineOptionCard({
    required this.strings,
    required this.heroine,
    required this.selected,
    required this.onTap,
  });

  final AppStrings strings;
  final Heroine heroine;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppSurfaceCard(
      onTap: onTap,
      isSelected: selected,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.lavender.withValues(alpha: 0.5),
            child: Text(
              heroine.heroineName.characters.first.toUpperCase(),
              style: Theme.of(context).textTheme.titleMedium?.copyWith(color: AppColors.magenta),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  heroine.heroineName,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                AppTag(
                  data: AppTagData(
                    label: strings.archetypeTitle(heroine.archetype),
                    variant: AppTagVariant.lavender,
                  ),
                ),
              ],
            ),
          ),
          if (selected) const Icon(Icons.check_circle_rounded, color: AppColors.magenta, size: 22),
        ],
      ),
    );
  }
}

class CoachingStartCard extends StatelessWidget {
  const CoachingStartCard({
    super.key,
    required this.strings,
    required this.heroineName,
    required this.isLoading,
    required this.onStart,
  });

  final AppStrings strings;
  final String heroineName;
  final bool isLoading;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.lg, AppSpacing.pageHorizontal, 0),
      child: AppPrimaryButton(
        label: isLoading ? strings.coachingOpeningChat : strings.coachingStartWith(heroineName),
        isLoading: isLoading,
        onPressed: onStart,
        trailingIcon: Icons.chat_bubble_rounded,
        expand: true,
      ),
    );
  }
}

class CoachingCustomizeCard extends StatelessWidget {
  const CoachingCustomizeCard({
    super.key,
    required this.strings,
    required this.heroineName,
    required this.isLoading,
    required this.onStart,
  });

  final AppStrings strings;
  final String heroineName;
  final bool isLoading;
  final VoidCallback? onStart;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.md, AppSpacing.pageHorizontal, 0),
      child: AppSurfaceCard(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(color: AppColors.blush, shape: BoxShape.circle),
                  child: const Icon(Icons.auto_fix_high_rounded, color: AppColors.magenta, size: 20),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.coachingCustomizeHeroine, style: Theme.of(context).textTheme.titleMedium),
                      Text(strings.coachingCustomizeSubtitle, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            AppOutlinedButton(
              label: isLoading ? strings.coachingOpeningChat : strings.coachingCustomizeWith(heroineName),
              onPressed: onStart,
              icon: Icons.tune_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class CoachingHistoryTile extends StatelessWidget {
  const CoachingHistoryTile({
    super.key,
    required this.strings,
    required this.chat,
    required this.dateLabel,
    required this.onTap,
  });

  final AppStrings strings;
  final CoachingChatSummary chat;
  final String dateLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isEdit = chat.kind.isHeroineEdit;
    final title = isEdit
        ? '${strings.coachingCustomizeHistory}: ${chat.heroineName}'
        : strings.coachingChatWith(chat.heroineName);
    final preview = chat.preview ?? strings.coachingTapToContinue;

    return AppSurfaceCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppColors.greenSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              isEdit ? Icons.auto_fix_high_rounded : Icons.forum_outlined,
              color: AppColors.magenta,
              size: 20,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  preview,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        height: 1.35,
                      ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (dateLabel.isNotEmpty) ...[
            const SizedBox(width: AppSpacing.sm),
            Text(
              dateLabel,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.textSecondary),
            ),
          ],
          const SizedBox(width: 4),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary, size: 20),
        ],
      ),
    );
  }
}

class CoachingMessageBubble extends StatelessWidget {
  const CoachingMessageBubble({
    super.key,
    required this.strings,
    required this.message,
    this.displayContent,
  });

  final AppStrings strings;
  final CoachingMessage message;
  final String? displayContent;

  String get _content => displayContent ?? message.content;

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.84;

    if (isUser) {
      return Align(
        alignment: Alignment.centerRight,
        child: Container(
          margin: const EdgeInsets.only(bottom: AppSpacing.md),
          constraints: BoxConstraints(maxWidth: maxWidth),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: AppColors.magenta,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              topRight: Radius.circular(18),
              bottomLeft: Radius.circular(18),
              bottomRight: Radius.circular(6),
            ),
          ),
          child: Text(
            _content,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.surface,
                  height: 1.45,
                ),
          ),
        ),
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: AppSpacing.md),
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            CircleAvatar(
              radius: 14,
              backgroundColor: AppColors.lavender.withValues(alpha: 0.65),
              child: const Icon(Icons.auto_awesome, size: 14, color: AppColors.magenta),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(6),
                    topRight: Radius.circular(18),
                    bottomLeft: Radius.circular(18),
                    bottomRight: Radius.circular(18),
                  ),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.cardShadow.withValues(alpha: 0.05),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.commonCoach,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: AppColors.magenta,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _content,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: AppColors.navy,
                              height: 1.5,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CoachingTypingIndicator extends StatelessWidget {
  const CoachingTypingIndicator({super.key, required this.strings});

  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md, left: 36),
      child: Row(
        children: [
          const SizedBox(
            width: 18,
            height: 18,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.magenta),
          ),
          const SizedBox(width: 10),
          Text(
            strings.coachingReflecting,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

class CoachingInputBar extends StatelessWidget {
  const CoachingInputBar({
    super.key,
    required this.strings,
    required this.controller,
    required this.isSending,
    required this.onSend,
    this.placeholder,
  });

  final AppStrings strings;
  final TextEditingController controller;
  final bool isSending;
  final VoidCallback onSend;
  final String? placeholder;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppSpacing.pageHorizontal, AppSpacing.sm, AppSpacing.pageHorizontal, AppSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              minLines: 1,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              onSubmitted: (_) => onSend(),
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: InputDecoration(
                hintText: placeholder ?? strings.coachingInputPlaceholder,
                hintStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
                filled: true,
                fillColor: AppColors.background,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                  borderSide: const BorderSide(color: AppColors.magenta, width: 1.5),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Material(
            color: isSending ? AppColors.magenta.withValues(alpha: 0.5) : AppColors.magenta,
            shape: const CircleBorder(),
            child: InkWell(
              onTap: isSending ? null : onSend,
              customBorder: const CircleBorder(),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Center(
                  child: isSending
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.surface),
                        )
                      : const Icon(Icons.arrow_upward_rounded, color: AppColors.surface, size: 22),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
