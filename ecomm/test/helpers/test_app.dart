import 'package:ecomm/core/storage/preferences.dart';
import 'package:ecomm/core/storage/token_storage.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/catalog/data/catalog_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_catalog_repository.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

/// Surcharges communes : préférences en mémoire, stockage de jetons mocké et
/// catalogue en mémoire (aucun appel réseau depuis l'accueil).
Future<List<Override>> baseOverrides({
  TokenStorage? tokenStorage,
  Map<String, Object> preferences = const {},
  CatalogRepository? catalogRepository,
}) async {
  SharedPreferences.setMockInitialValues(preferences);
  final prefs = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    catalogRepositoryProvider.overrideWithValue(
      catalogRepository ?? FakeCatalogRepository(),
    ),
    if (tokenStorage != null)
      tokenStorageProvider.overrideWithValue(tokenStorage),
  ];
}

/// Monte un widget isolé avec le thème de l'app.
extension PumpApp on WidgetTester {
  Future<void> pumpThemed(
    Widget child, {
    List<Override> overrides = const [],
  }) => pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: AppTheme.light,
        home: Scaffold(body: child),
      ),
    ),
  );
}
