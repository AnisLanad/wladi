import 'package:ecomm/features/cart/data/cart_local_storage.dart';
import 'package:ecomm/features/cart/domain/cart_entities.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<CartLocalStorage> storage([
  Map<String, Object> initial = const {},
]) async {
  SharedPreferences.setMockInitialValues(initial);
  return CartLocalStorage(await SharedPreferences.getInstance());
}

void main() {
  test('vide par défaut', () async {
    expect((await storage()).read(), isEmpty);
  });

  test('write puis read conserve l\'ordre et les champs', () async {
    final s = await storage();
    await s.write(const [
      GuestCartEntry(productId: 'a', quantity: 2, variantId: 4),
      GuestCartEntry(productId: 'b', quantity: 1, selected: false),
    ]);
    final read = s.read();
    expect(read.map((e) => e.productId), ['a', 'b']);
    expect(read[0].variantId, 4);
    expect(read[1].selected, isFalse);
  });

  test('clé cart.guest_items', () async {
    expect(CartLocalStorage.key, 'cart.guest_items');
  });

  test('JSON corrompu ou non-liste : panier vide', () async {
    expect((await storage({'cart.guest_items': '{oups'})).read(), isEmpty);
    expect((await storage({'cart.guest_items': '{"a":1}'})).read(), isEmpty);
  });

  test('entrées invalides ignorées', () async {
    final s = await storage({
      'cart.guest_items':
          '[{"product_id":"a","quantity":1},{"quantity":3},"x",{"product_id":"b","quantity":0}]',
    });
    expect(s.read().map((e) => e.productId), ['a']);
  });

  test('plafonné à 100 entrées', () async {
    final s = await storage();
    await s.write([
      for (var i = 0; i < 120; i++)
        GuestCartEntry(productId: 'p$i', quantity: 1),
    ]);
    expect(s.read(), hasLength(100));
  });

  test('clear vide', () async {
    final s = await storage();
    await s.write(const [GuestCartEntry(productId: 'a', quantity: 1)]);
    await s.clear();
    expect(s.read(), isEmpty);
  });
}
