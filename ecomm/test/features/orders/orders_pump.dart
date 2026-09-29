import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/orders/data/orders_repository_impl.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'orders_fixtures.dart';

Future<void> pumpOrders(
  WidgetTester tester,
  Widget child, {
  required MockOrdersRepository repo,
}) async {
  await initializeDateFormatting('fr');
  tester.view.physicalSize = const Size(440, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [ordersRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(theme: AppTheme.light, home: child),
    ),
  );
  await tester.pump();
}
