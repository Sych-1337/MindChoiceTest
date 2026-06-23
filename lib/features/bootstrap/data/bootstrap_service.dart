import 'package:mind_choices_app/core/firebase/firebase_auth_service.dart';
import 'package:mind_choices_app/core/utils/recovery_code.dart';
import 'package:mind_choices_app/features/bootstrap/data/remote_recovery_service.dart';
import 'package:mind_choices_app/features/bootstrap/data/user_repository.dart';
import 'package:mind_choices_app/features/bootstrap/domain/user_profile.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_repository.dart';
import 'package:mind_choices_app/features/heroine/data/local_heroine_store.dart';
import 'package:mind_choices_app/features/heroine/data/heroine_portrait_hydrator.dart';
import 'package:mind_choices_app/features/heroine/domain/heroine_models.dart';

class BootstrapResult {
  const BootstrapResult({
    this.profile,
    this.activeHeroine,
    this.savedHeroines = const [],
    this.authSession,
  });

  final UserProfile? profile;
  final Heroine? activeHeroine;
  final List<Heroine> savedHeroines;
  final FirebaseAuthSession? authSession;

  bool get hasActiveHeroine => activeHeroine != null;
  bool get canUseCloud => authSession?.canUseFirestore ?? false;
}

class BootstrapService {
  BootstrapService({
    UserRepository? userRepository,
    HeroineRepository? heroineRepository,
  })  : _users = userRepository ?? UserRepository(),
        _heroines = heroineRepository ?? HeroineRepository();

  final UserRepository _users;
  final HeroineRepository _heroines;

  Future<BootstrapResult> run() async {
    final session = await FirebaseAuthService.ensureSignedIn();
    if (!session.canUseFirestore) {
      final local = LocalHeroineStore();
      final activeHeroine = await local.loadActiveHeroine();
      final savedHeroines = await local.loadAllHeroines();
      return BootstrapResult(
        profile: null,
        activeHeroine: activeHeroine,
        savedHeroines: savedHeroines,
        authSession: session,
      );
    }

    final profile = await _users.ensureProfile();
    var activeHeroine = await _heroines.loadActiveHeroine();
    var savedHeroines = await _heroines.loadAllHeroines();

    final authUid = session.uid;
    if (activeHeroine != null) {
      activeHeroine = await HeroinePortraitHydrator.hydrateIfNeeded(
        heroine: activeHeroine,
        authUid: authUid,
      );
    }
    savedHeroines = await HeroinePortraitHydrator.hydrateAll(
      heroines: savedHeroines,
      authUid: authUid,
    );

    return BootstrapResult(
      profile: profile,
      activeHeroine: activeHeroine,
      savedHeroines: savedHeroines,
      authSession: session,
    );
  }
}

enum RecoveryStatus {
  restored,
  notFound,
  notAuthenticated,
  noHeroineSaved,
  serverUnavailable,
}

class RecoveryAttemptResult {
  const RecoveryAttemptResult._({
    required this.status,
    this.heroine,
    this.profile,
    this.recoveryCode,
  });

  const RecoveryAttemptResult.restored({
    required Heroine heroine,
    UserProfile? profile,
  }) : this._(status: RecoveryStatus.restored, heroine: heroine, profile: profile);

  const RecoveryAttemptResult.notFound()
      : this._(status: RecoveryStatus.notFound);

  const RecoveryAttemptResult.notAuthenticated()
      : this._(status: RecoveryStatus.notAuthenticated);

  const RecoveryAttemptResult.noHeroineSaved()
      : this._(status: RecoveryStatus.noHeroineSaved);

  const RecoveryAttemptResult.serverUnavailable({
    required String recoveryCode,
  }) : this._(
          status: RecoveryStatus.serverUnavailable,
          recoveryCode: recoveryCode,
        );

  final RecoveryStatus status;
  final Heroine? heroine;
  final UserProfile? profile;
  final String? recoveryCode;
}

class RecoveryService {
  RecoveryService({
    UserRepository? userRepository,
    HeroineRepository? heroineRepository,
    RemoteRecoveryService? remoteRecovery,
  })  : _users = userRepository ?? UserRepository(),
        _heroines = heroineRepository ?? HeroineRepository(),
        _remote = remoteRecovery ?? RemoteRecoveryService();

  final UserRepository _users;
  final HeroineRepository _heroines;
  final RemoteRecoveryService _remote;

  Future<RecoveryAttemptResult> attemptRestore(String rawCode) async {
    final lookup = await _users.lookupRecoveryCode(rawCode);
    if (lookup == null) {
      return const RecoveryAttemptResult.notFound();
    }

    final currentUid = _users.currentAuthUid;
    if (currentUid == null) {
      return const RecoveryAttemptResult.notAuthenticated();
    }

    if (lookup.authUid == currentUid) {
      return _restoreFromCurrentAccount();
    }

    return _restoreViaServer(rawCode);
  }

  Future<RecoveryAttemptResult> _restoreFromCurrentAccount() async {
    var heroine = await _heroines.loadActiveHeroine();
    if (heroine == null) {
      return const RecoveryAttemptResult.noHeroineSaved();
    }

    heroine = await HeroinePortraitHydrator.hydrateIfNeeded(
      heroine: heroine,
      authUid: _users.currentAuthUid,
    );

    UserProfile? profile;
    try {
      profile = await _users.ensureProfile();
      await _users.cacheProfile(profile);
    } catch (_) {
      profile = await _users.loadProfileFor(_users.currentAuthUid!);
    }

    return RecoveryAttemptResult.restored(heroine: heroine, profile: profile);
  }

  Future<RecoveryAttemptResult> _restoreViaServer(String rawCode) async {
    try {
      final exchange = await _remote.exchangeCode(
        RecoveryCode.normalize(rawCode) ?? rawCode,
      );

      final session = await FirebaseAuthService.signInWithCustomToken(exchange.customToken);
      if (!session.canUseFirestore) {
        return const RecoveryAttemptResult.notAuthenticated();
      }

      var heroine = await _heroines.loadActiveHeroine();
      if (heroine == null) {
        return const RecoveryAttemptResult.noHeroineSaved();
      }

      heroine = await HeroinePortraitHydrator.hydrateIfNeeded(
        heroine: heroine,
        authUid: exchange.authUid,
      );

      UserProfile? profile;
      try {
        profile = await _users.ensureProfile();
        await _users.cacheProfile(profile);
      } catch (_) {
        profile = await _users.loadProfileFor(exchange.authUid);
      }

      return RecoveryAttemptResult.restored(heroine: heroine, profile: profile);
    } on RecoveryExchangeException catch (error) {
      if (error.code == 'recovery_code_not_found') {
        return const RecoveryAttemptResult.notFound();
      }
      if (error.statusCode == 503 || error.code == 'mindchoices_firebase_not_ready') {
        return RecoveryAttemptResult.serverUnavailable(
          recoveryCode: RecoveryCode.normalize(rawCode) ?? rawCode,
        );
      }
      rethrow;
    }
  }
}
