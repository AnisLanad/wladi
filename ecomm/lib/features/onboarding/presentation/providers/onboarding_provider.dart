import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/onboarding_storage.dart';

/// `true` une fois l'onboarding terminé ou passé (lu par le routeur).
class OnboardingNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(onboardingStorageProvider).isDone;

  Future<void> complete() async {
    state = true;
    await ref.read(onboardingStorageProvider).markDone();
  }
}

final onboardingDoneProvider = NotifierProvider<OnboardingNotifier, bool>(
  OnboardingNotifier.new,
);
