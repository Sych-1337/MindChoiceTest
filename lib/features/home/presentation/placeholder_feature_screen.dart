import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/core/l10n/app_language_provider.dart';
import 'package:mind_choices_app/core/widgets/app_empty_state.dart';
import 'package:mind_choices_app/core/widgets/app_scaffold.dart';

enum PlaceholderFeatureKind { journal, dailyReflection, chapter2 }

class PlaceholderFeatureScreen extends ConsumerWidget {
  const PlaceholderFeatureScreen({super.key, required this.kind});

  final PlaceholderFeatureKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final title = switch (kind) {
      PlaceholderFeatureKind.journal => s.placeholderJournal,
      PlaceholderFeatureKind.dailyReflection => s.placeholderDailyReflection,
      PlaceholderFeatureKind.chapter2 => s.placeholderChapter2,
    };

    return AppScaffold(
      showBackButton: true,
      title: title,
      body: AppEmptyState(
        title: s.commonComingSoon,
        message: s.placeholderComingSoonBody(title),
        icon: Icons.hourglass_empty_outlined,
        actionLabel: s.commonGoBack,
        onAction: () => context.pop(),
      ),
    );
  }
}
