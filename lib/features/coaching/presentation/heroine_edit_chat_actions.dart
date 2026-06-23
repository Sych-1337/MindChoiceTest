import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mind_choices_app/features/coaching/presentation/coaching_providers.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

Future<void> startHeroineEditChat(
  BuildContext context,
  WidgetRef ref,
  Heroine heroine,
) async {
  final session = await ref.read(coachingChatRepositoryProvider).createEditChat(heroine);
  if (!context.mounted) return;
  ref.invalidate(coachingChatListProvider);
  await context.push('/coaching/chat/${session.summary.id}');
}
