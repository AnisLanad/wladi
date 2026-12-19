import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/checkout/data/checkout_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'checkout_fixtures.dart';

/// Monte [child] dans un `GoRouter` (les écrans appellent `context.canPop()`)
/// avec un dépôt de checkout mocké ; retourne le conteneur Riverpod.
Future<ProviderContainer> pumpCheckout(
  WidgetTester tester,
  Widget child, {
  required MockCheckoutRepository repo,
  List<Override> overrides = const [],
  bool scaffold = true,
}) async {
  tester.view.physicalSize = const Size(440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final router = GoRouter(
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => scaffold ? Scaffold(body: child) : child,
      ),
    ],
  );
  addTearDown(router.dispose);
  final container = ProviderContainer(
    overrides: [
      checkoutRepositoryProvider.overrideWithValue(repo),
      ...overrides,
    ],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
    ),
  );
  await tester.pump();
  return container;
}
