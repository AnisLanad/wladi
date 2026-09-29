import 'package:ecomm/core/theme/app_colors.dart';
import 'package:ecomm/features/orders/domain/order_entities.dart';
import 'package:ecomm/features/orders/presentation/widgets/order_status_chip.dart';
import 'package:ecomm/features/orders/presentation/widgets/order_timeline.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../../../helpers/test_app.dart';

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('OrderStatusChip', () {
    test('couleurs par statut', () {
      expect(
        OrderStatusChip.colors(OrderStatus.received).$2,
        AppColors.alertWarningText,
      );
      expect(
        OrderStatusChip.colors(OrderStatus.delivered).$2,
        AppColors.alertSuccessText,
      );
      expect(
        OrderStatusChip.colors(OrderStatus.cancelled).$2,
        AppColors.alertErrorText,
      );
      expect(
        OrderStatusChip.colors(OrderStatus.shipped).$2,
        AppColors.textMain,
      );
    });

    testWidgets('affiche le libellé de chaque statut', (tester) async {
      for (final status in OrderStatus.values) {
        await tester.pumpThemed(OrderStatusChip(status: status));
        expect(find.text(status.label), findsOneWidget);
      }
    });
  });

  group('OrderTimeline', () {
    testWidgets('étapes franchies horodatées, futures « En attente »', (
      tester,
    ) async {
      await tester.pumpThemed(
        OrderTimeline(
          steps: [
            TimelineStep(
              status: OrderStatus.received,
              label: 'Commande reçue',
              at: DateTime(2026, 9, 15, 14, 30),
              done: true,
            ),
            const TimelineStep(status: OrderStatus.delivered, label: 'Livrée'),
          ],
        ),
      );
      expect(find.text('Commande reçue'), findsOneWidget);
      expect(find.text('15 sept. 14:30'), findsOneWidget);
      expect(find.text('Livrée'), findsOneWidget);
      expect(find.text('En attente'), findsOneWidget);
    });

    testWidgets('étape annulée : icône de croix', (tester) async {
      await tester.pumpThemed(
        OrderTimeline(
          steps: [
            TimelineStep(
              status: OrderStatus.cancelled,
              label: 'Annulée',
              at: DateTime(2026, 9, 15),
              done: true,
            ),
          ],
        ),
      );
      expect(find.byIcon(Icons.close), findsOneWidget);
    });
  });
}
