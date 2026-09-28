import 'package:ecomm/core/utils/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('fr');
  });

  group('Formatters.price', () {
    test('formate un entier avec deux decimales et la devise DZD', () {
      expect(Formatters.price(3500), '3500.00 DZD');
    });

    test('formate un montant decimal', () {
      expect(Formatters.price(19.9), '19.90 DZD');
    });

    test('priceAmount() omet la devise', () {
      expect(Formatters.priceAmount(3500), '3500.00');
    });
  });

  group('Formatters.priceShort / parseAmount', () {
    test('priceShort -> « 600 DA »', () {
      expect(Formatters.priceShort(600), '600 DA');
    });

    test('parseAmount lit les chaines de l API', () {
      expect(Formatters.parseAmount('3500.00'), 3500);
      expect(Formatters.parseAmount(12), 12);
      expect(Formatters.parseAmount('abc'), 0);
      expect(Formatters.parseAmount(null), 0);
    });
  });

  group('Formatters.date', () {
    test('formate une date en francais', () {
      final result = Formatters.date(DateTime(2024, 12, 25));
      expect(result, contains('2024'));
      expect(result, contains('25'));
    });
  });
}
