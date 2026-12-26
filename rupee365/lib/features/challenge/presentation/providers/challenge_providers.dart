import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/core_providers.dart';
import '../../../savings/domain/entities/saving_entry_entity.dart';
import '../../data/repositories/drift_challenge_repository.dart';
import '../../domain/entities/challenge_entity.dart';
import '../../domain/entities/challenge_summary.dart';
import '../../domain/repositories/challenge_repository.dart';
import '../../domain/usecases/calculate_challenge_progress.dart';
import '../../domain/usecases/create_challenge_usecase.dart';
import '../../domain/usecases/delete_challenge_usecase.dart';
import '../../domain/usecases/update_challenge_reminder_usecase.dart';
import '../../../savings/presentation/providers/savings_providers.dart';

final challengeRepositoryProvider = Provider<ChallengeRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftChallengeRepository(db);
});

final createChallengeUseCaseProvider = Provider<CreateChallengeUseCase>((ref) {
  return CreateChallengeUseCase(ref.watch(challengeRepositoryProvider));
});

final deleteChallengeUseCaseProvider = Provider<DeleteChallengeUseCase>((ref) {
  return DeleteChallengeUseCase(ref.watch(challengeRepositoryProvider));
});

final updateChallengeReminderUseCaseProvider =
    Provider<UpdateChallengeReminderUseCase>((ref) {
      return UpdateChallengeReminderUseCase(
        ref.watch(challengeRepositoryProvider),
      );
    });

/// Live stream of all challenges (newest first).
final challengesListProvider = StreamProvider<List<ChallengeEntity>>((ref) {
  return ref.watch(challengeRepositoryProvider).watchAllChallenges();
});

/// Live stream of a single challenge by [id].
final challengeByIdProvider = StreamProvider.family<ChallengeEntity?, int>((
  ref,
  id,
) {
  return ref.watch(challengeRepositoryProvider).watchChallengeById(id);
});

/// Computes a live [ChallengeSummary] for a given challenge ID.
final challengeSummaryProvider = Provider.family<ChallengeSummary?, int>((
  ref,
  challengeId,
) {
  final challenge = ref.watch(challengeByIdProvider(challengeId)).value;
  if (challenge == null) return null;

  final entries =
      ref.watch(challengeEntriesProvider(challengeId)).value ??
      const <SavingEntryEntity>[];

  return CalculateChallengeProgress.compute(
    challengeLength: challenge.challengeLength,
    entries: entries,
  );
});

/// Persisted currently selected challenge ID on the dashboard.
class ActiveChallengeIdNotifier extends Notifier<int?> {
  @override
  int? build() {
    return ref.watch(storageServiceProvider).activeChallengeId;
  }

  Future<void> setActiveChallenge(int? id) async {
    state = id;
    await ref.read(storageServiceProvider).setActiveChallengeId(id);
  }
}

final activeChallengeIdProvider =
    NotifierProvider<ActiveChallengeIdNotifier, int?>(
      ActiveChallengeIdNotifier.new,
    );

/// Resolves the currently active challenge to show on the dashboard.
/// Falls back to the first incomplete challenge, then the most recent challenge.
final currentDashboardChallengeProvider = Provider<ChallengeEntity?>((ref) {
  final challenges = ref.watch(challengesListProvider).value;
  if (challenges == null || challenges.isEmpty) return null;

  final selectedId = ref.watch(activeChallengeIdProvider);
  if (selectedId != null) {
    for (final c in challenges) {
      if (c.id == selectedId) return c;
    }
  }

  // Prefer active challenge, then not-started, then newest completed.
  for (final c in challenges) {
    if (c.isActive) return c;
  }
  for (final c in challenges) {
    if (c.isNotStarted) return c;
  }
  return challenges.first;
});
