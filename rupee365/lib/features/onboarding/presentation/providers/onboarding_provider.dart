import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/core_providers.dart';

class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() {
    return ref.watch(storageServiceProvider).isOnboardingComplete;
  }

  Future<void> completeOnboarding() async {
    await ref.read(storageServiceProvider).setOnboardingComplete(true);
    state = true;
  }
}

final onboardingCompleteProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
