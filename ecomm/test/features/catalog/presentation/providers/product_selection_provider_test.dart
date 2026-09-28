import 'package:ecomm/features/catalog/presentation/providers/product_selection_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer container;

  setUp(() {
    container = ProviderContainer();
    addTearDown(container.dispose);
  });

  ProductSelectionNotifier notifier() =>
      container.read(productSelectionProvider('p1').notifier);

  test('etat initial : aucune option, quantite 1', () {
    final state = container.read(productSelectionProvider('p1'));
    expect(state.size, isNull);
    expect(state.color, isNull);
    expect(state.quantity, 1);
  });

  test('selectSize choisit puis re-taper desselectionne', () {
    notifier().selectSize('M');
    expect(container.read(productSelectionProvider('p1')).size, 'M');

    notifier().selectSize('M');
    expect(container.read(productSelectionProvider('p1')).size, isNull);
  });

  test('selectColor choisit puis re-taper desselectionne', () {
    notifier().selectColor('Noir');
    expect(container.read(productSelectionProvider('p1')).color, 'Noir');

    notifier().selectColor('Noir');
    expect(container.read(productSelectionProvider('p1')).color, isNull);
  });

  test('changer de taille reinitialise la quantite a 1', () {
    notifier()
      ..selectSize('M')
      ..increment()
      ..increment();
    expect(container.read(productSelectionProvider('p1')).quantity, 3);

    notifier().selectSize('L');
    expect(container.read(productSelectionProvider('p1')).quantity, 1);
  });

  test('changer de couleur reinitialise la quantite a 1', () {
    notifier()
      ..increment()
      ..increment();
    expect(container.read(productSelectionProvider('p1')).quantity, 3);

    notifier().selectColor('Blanc');
    expect(container.read(productSelectionProvider('p1')).quantity, 1);
  });

  test('increment est plafonne au stock max', () {
    final n = notifier();
    n.increment(max: 2);
    n.increment(max: 2);
    n.increment(max: 2);

    expect(container.read(productSelectionProvider('p1')).quantity, 2);
  });

  test('increment sans max ne plafonne pas (precommande)', () {
    final n = notifier();
    for (var i = 0; i < 5; i++) {
      n.increment();
    }

    expect(container.read(productSelectionProvider('p1')).quantity, 6);
  });

  test('decrement ne descend jamais sous 1', () {
    final n = notifier();
    n.decrement();
    expect(container.read(productSelectionProvider('p1')).quantity, 1);

    n.increment();
    n.decrement();
    expect(container.read(productSelectionProvider('p1')).quantity, 1);
  });

  test('deux slugs ont un etat independant', () {
    container.read(productSelectionProvider('p1').notifier).selectSize('M');
    container.read(productSelectionProvider('p2').notifier).selectSize('L');

    expect(container.read(productSelectionProvider('p1')).size, 'M');
    expect(container.read(productSelectionProvider('p2')).size, 'L');
  });
}
