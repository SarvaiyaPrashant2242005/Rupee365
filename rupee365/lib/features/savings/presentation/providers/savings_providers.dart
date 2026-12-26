import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/core_providers.dart';
import '../../data/repositories/drift_savings_repository.dart';
import '../../domain/entities/daily_savings_group.dart';
import '../../domain/entities/saving_entry_entity.dart';
import '../../domain/repositories/savings_repository.dart';
import '../../domain/usecases/delete_saving_entry_usecase.dart';
import '../../domain/usecases/group_savings_by_date.dart';
import '../../domain/usecases/save_selected_numbers_usecase.dart';

final savingsRepositoryProvider = Provider<SavingsRepository>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return DriftSavingsRepository(db);
});

final saveSelectedNumbersUseCaseProvider = Provider<SaveSelectedNumbersUseCase>(
  (ref) => SaveSelectedNumbersUseCase(ref.watch(savingsRepositoryProvider)),
);

final deleteSavingEntryUseCaseProvider = Provider<DeleteSavingEntryUseCase>(
  (ref) => DeleteSavingEntryUseCase(ref.watch(savingsRepositoryProvider)),
);

/// Live stream of all saved entries for [challengeId].
final challengeEntriesProvider =
    StreamProvider.family<List<SavingEntryEntity>, int>((ref, challengeId) {
      return ref
          .watch(savingsRepositoryProvider)
          .watchEntriesForChallenge(challengeId);
    });

/// Set of already-saved numbers for O(1) lookup inside the number grid.
final savedNumbersSetProvider = Provider.family<Set<int>, int>((
  ref,
  challengeId,
) {
  final entries =
      ref.watch(challengeEntriesProvider(challengeId)).value ??
      const <SavingEntryEntity>[];
  return entries.map((e) => e.selectedNumber).toSet();
});

/// Savings grouped by local calendar date (newest first) for history screen.
final groupedSavingsHistoryProvider =
    Provider.family<List<DailySavingsGroup>, int>((ref, challengeId) {
      final entries =
          ref.watch(challengeEntriesProvider(challengeId)).value ??
          const <SavingEntryEntity>[];
      return GroupSavingsByDate.call(entries);
    });

/// Tracks temporary unsaved multi-number selections for the active session.
class PendingSelectionState {
  const PendingSelectionState({this.challengeId, this.numbers = const <int>{}});

  final int? challengeId;
  final Set<int> numbers;

  int get count => numbers.length;
  int get totalAmount => numbers.fold<int>(0, (sum, n) => sum + n);
  bool get isEmpty => numbers.isEmpty;
  bool contains(int number) => numbers.contains(number);
  List<int> get sortedList => numbers.toList()..sort();
}

class PendingSelectionNotifier extends Notifier<PendingSelectionState> {
  @override
  PendingSelectionState build() => const PendingSelectionState();

  void toggleNumber({required int challengeId, required int number}) {
    final currentNumbers = state.challengeId == challengeId
        ? Set<int>.from(state.numbers)
        : <int>{};

    if (!currentNumbers.remove(number)) {
      currentNumbers.add(number);
    }

    state = PendingSelectionState(
      challengeId: challengeId,
      numbers: Set<int>.unmodifiable(currentNumbers),
    );
  }

  void removeNumber(int number) {
    if (!state.numbers.contains(number)) return;
    final updated = Set<int>.from(state.numbers)..remove(number);
    state = PendingSelectionState(
      challengeId: state.challengeId,
      numbers: Set<int>.unmodifiable(updated),
    );
  }

  void clear() {
    state = const PendingSelectionState();
  }

  PendingSelectionState forChallenge(int challengeId) {
    if (state.challengeId != challengeId) {
      return const PendingSelectionState();
    }
    return state;
  }
}

final pendingSelectionProvider =
    NotifierProvider<PendingSelectionNotifier, PendingSelectionState>(
      PendingSelectionNotifier.new,
    );
