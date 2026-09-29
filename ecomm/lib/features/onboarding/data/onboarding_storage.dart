import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/preferences.dart';

/// Drapeau local « onboarding vu » (première ouverture de l'app).
class OnboardingStorage {
  OnboardingStorage(this._prefs);

  final SharedPreferences _prefs;

  static const key = 'onboarding_done';

  bool get isDone => _prefs.getBool(key) ?? false;

  Future<void> markDone() => _prefs.setBool(key, true);
}

final onboardingStorageProvider = Provider<OnboardingStorage>(
  (ref) => OnboardingStorage(ref.watch(sharedPreferencesProvider)),
);
