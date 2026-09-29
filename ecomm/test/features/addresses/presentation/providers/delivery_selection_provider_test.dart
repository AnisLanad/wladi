import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/addresses/presentation/providers/delivery_selection_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late ProviderContainer c;
  DeliverySelection read() => c.read(deliverySelectionProvider);
  DeliverySelectionNotifier notifier() =>
      c.read(deliverySelectionProvider.notifier);

  setUp(() {
    c = ProviderContainer();
    addTearDown(c.dispose);
  });

  test('état initial : domicile, rien de sélectionné', () {
    expect(read().addressId, isNull);
    expect(read().mode, DeliveryMode.home);
    expect(read().stopdeskId, isNull);
  });

  test('selectMode / selectStopdesk', () {
    notifier().selectMode(DeliveryMode.stopdesk);
    notifier().selectStopdesk(const Stopdesk(id: 7, name: 'Bureau A'));
    expect(read().mode, DeliveryMode.stopdesk);
    expect(read().stopdeskId, 7);
    expect(read().stopdeskName, 'Bureau A');
  });

  test('selectStopdesk(null) efface le bureau', () {
    notifier().selectStopdesk(const Stopdesk(id: 7, name: 'Bureau A'));
    notifier().selectStopdesk(null);
    expect(read().stopdeskId, isNull);
    expect(read().stopdeskName, isNull);
  });

  test('selectAddress : nouvelle adresse remet le stop-desk à null', () {
    notifier().selectAddress('a1');
    notifier().selectMode(DeliveryMode.stopdesk);
    notifier().selectStopdesk(const Stopdesk(id: 7, name: 'Bureau A'));
    notifier().selectAddress('a2');
    expect(read().addressId, 'a2');
    expect(read().stopdeskId, isNull);
    expect(read().stopdeskName, isNull);
    expect(read().mode, DeliveryMode.stopdesk); // le mode est conservé
  });

  test('selectAddress : même adresse ne touche pas au bureau choisi', () {
    notifier().selectAddress('a1');
    notifier().selectStopdesk(const Stopdesk(id: 7, name: 'Bureau A'));
    notifier().selectAddress('a1');
    expect(read().stopdeskId, 7);
  });

  test('reset', () {
    notifier().selectAddress('a1');
    notifier().selectMode(DeliveryMode.stopdesk);
    notifier().reset();
    expect(read(), const DeliverySelection());
  });
}
