import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/fake_catalog_repository.dart';

void main() {
  final detail = CatalogFixtures.detail;

  test('findVariant exige une selection complete', () {
    expect(detail.findVariant(size: 'M'), isNull);
    expect(detail.findVariant(size: 'M', color: 'Noir')?.id, 3);
  });

  test('prix et stock suivent la variante choisie', () {
    expect(detail.priceFor(size: 'M', color: 'Noir'), 3700);
    expect(detail.priceFor(size: 'M'), 3500);
    expect(detail.stockFor(size: 'S', color: 'Blanc'), 0);
    expect(detail.canOrder(size: 'S', color: 'Blanc'), isFalse);
    expect(detail.canOrder(size: 'S', color: 'Noir'), isTrue);
  });

  test('options indisponibles selon l autre option', () {
    expect(detail.isColorAvailable('Blanc'), isFalse);
    expect(detail.isSizeAvailable('S', color: 'Noir'), isTrue);
    expect(
      detail.copyWith(allowBackorder: true).isColorAvailable('Blanc'),
      isTrue,
    );
  });
}
