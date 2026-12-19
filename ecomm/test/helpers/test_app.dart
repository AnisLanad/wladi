import 'package:ecomm/core/storage/preferences.dart';
import 'package:ecomm/core/storage/token_storage.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/catalog/data/catalog_repository_impl.dart';
import 'package:ecomm/features/catalog/data/image_search_repository_impl.dart';
import 'package:ecomm/features/catalog/domain/catalog_repository.dart';
import 'package:ecomm/features/catalog/domain/image_search_repository.dart';
import 'package:ecomm/features/onboarding/data/onboarding_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_catalog_repository.dart';
import 'fake_image_search_repository.dart';

class MockTokenStorage extends Mock implements TokenStorage {}

/// Tarifs nationaux de test (encart livraison du détail produit).
const testShippingInfo = ShippingInfo(
  home: ShippingOption(
    mode: DeliveryMode.home,
    fee: 600,
    baseFee: 600,
    deliveryDays: '2-4',
  ),
  stopdesk: ShippingOption(
    mode: DeliveryMode.stopdesk,
    fee: 400,
    baseFee: 400,
    deliveryDays: '2-3',
  ),
);

/// Surcharges communes : préférences en mémoire, stockage de jetons mocké,
/// catalogue, recherche par image (activée) et tarifs de livraison en
/// mémoire (aucun appel réseau).
Future<List<Override>> baseOverrides({
  TokenStorage? tokenStorage,
  Map<String, Object> preferences = const {},
  CatalogRepository? catalogRepository,
  ImageSearchRepository? imageSearchRepository,
}) async {
  // Onboarding déjà vu par défaut (Module 9) : les parcours testés partent
  // directement de l'accueil.
  SharedPreferences.setMockInitialValues({
    OnboardingStorage.key: true,
    ...preferences,
  });
  final prefs = await SharedPreferences.getInstance();
  return [
    sharedPreferencesProvider.overrideWithValue(prefs),
    catalogRepositoryProvider.overrideWithValue(
      catalogRepository ?? FakeCatalogRepository(),
    ),
    imageSearchRepositoryProvider.overrideWithValue(
      imageSearchRepository ?? FakeImageSearchRepository(),
    ),
    shippingInfoProvider.overrideWith((ref) async => testShippingInfo),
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
