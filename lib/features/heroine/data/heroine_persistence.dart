import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/features/bootstrap/presentation/bootstrap_provider.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';
import 'package:mind_choices_app/features/heroine/presentation/heroine_creation_provider.dart';

Future<void> persistActiveHeroine(WidgetRef ref, Heroine heroine) async {
  final session = await FirebaseAuthService.ensureSignedIn();

  if (session.canUseFirestore) {
    await ref.read(heroineRepositoryProvider).saveActiveHeroine(heroine);
  } else {
    await ref.read(localHeroineStoreProvider).saveActiveHeroine(heroine);
  }

  ref.read(activeHeroineProvider.notifier).state = heroine;
  final saved = ref.read(savedHeroinesProvider);
  ref.read(savedHeroinesProvider.notifier).state = [
    heroine,
    ...saved.where((item) => item.id != heroine.id),
  ];
}
