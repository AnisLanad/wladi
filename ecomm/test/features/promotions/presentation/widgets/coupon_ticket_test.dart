import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/core/utils/formatters.dart';
import 'package:ecomm/features/promotions/domain/promotion_entities.dart';
import 'package:ecomm/features/promotions/presentation/widgets/coupon_ticket.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

const percent = PublicCoupon(
  code: 'BACK2SCHOOL',
  name: 'Back to school',
  description: '10 % sur la rentrée',
  value: 10,
  maxDiscount: 500,
  minOrderAmount: 3000,
);

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('CouponTicket.benefit', () {
    test('pourcentage entier ou décimal', () {
      expect(CouponTicket.benefit(percent), '-10 %');
      expect(
        CouponTicket.benefit(percent.copyWith(value: 12.5)),
        '-12.5 %',
      );
    });

    test('montant fixe et livraison offerte', () {
      expect(
        CouponTicket.benefit(
          const PublicCoupon(
            code: 'F',
            name: 'F',
            type: CouponType.fixed,
            value: 500,
          ),
        ),
        '-${Formatters.price(500)}',
      );
      expect(
        CouponTicket.benefit(
          const PublicCoupon(
            code: 'S',
            name: 'S',
            type: CouponType.freeShipping,
          ),
        ),
        'Livraison offerte',
      );
    });
  });

  group('CouponTicket.conditions', () {
    test('minimum, plafond et échéance', () {
      final list = CouponTicket.conditions(
        percent.copyWith(endsAt: DateTime(2026, 12, 31, 12)),
      );
      expect(list, [
        'Dès ${Formatters.price(3000)} d’achat',
        'Remise max. ${Formatters.price(500)}',
        'Jusqu’au ${Formatters.date(DateTime(2026, 12, 31, 12))}',
      ]);
    });

    test('plafond ignoré hors pourcentage ; minimum nul ignoré', () {
      expect(
        CouponTicket.conditions(
          const PublicCoupon(
            code: 'F',
            name: 'F',
            type: CouponType.fixed,
            value: 5,
            maxDiscount: 10,
            minOrderAmount: 0,
          ),
        ),
        isEmpty,
      );
    });
  });

  group('widget', () {
    Future<void> pump(WidgetTester tester, PublicCoupon coupon) =>
        tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light,
            home: Scaffold(body: CouponTicket(coupon: coupon)),
          ),
        );

    testWidgets('affiche avantage, nom, description, conditions et code', (
      tester,
    ) async {
      await pump(tester, percent);
      expect(find.text('-10 %'), findsOneWidget);
      expect(find.text('Back to school'), findsOneWidget);
      expect(find.text('10 % sur la rentrée'), findsOneWidget);
      expect(find.text('BACK2SCHOOL'), findsOneWidget);
      expect(
        find.textContaining('Dès ${Formatters.price(3000)} d’achat'),
        findsOneWidget,
      );
      expect(find.text('Copier'), findsOneWidget);
    });

    testWidgets('« Copier » : presse-papiers + snackbar', (tester) async {
      String? copied;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await pump(tester, percent);
      await tester.tap(find.text('Copier'));
      await tester.pump();
      await tester.pump();
      expect(copied, 'BACK2SCHOOL');
      expect(find.textContaining('copié'), findsOneWidget);
    });
  });
}
