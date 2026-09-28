import 'package:ecomm/features/auth/presentation/providers/resend_countdown.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('demarre a 60 et descend jusqu\'a 0', () {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = resendCountdownProvider('sara@example.com');
      // `autoDispose` : garder un abonnement pour que le `Timer` du notifier
      // ne soit pas annule immediatement apres la lecture.
      container.listen(provider, (_, _) {});

      expect(container.read(provider), 60);

      async.elapse(const Duration(seconds: 60));

      expect(container.read(provider), 0);
    });
  });

  test('restart() repart de 60', () {
    fakeAsync((async) {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      final provider = resendCountdownProvider('sara@example.com');
      container.listen(provider, (_, _) {});

      container.read(provider);
      async.elapse(const Duration(seconds: 30));
      expect(container.read(provider), 30);

      container.read(provider.notifier).restart();

      expect(container.read(provider), 60);

      async.elapse(const Duration(seconds: 60));
      expect(container.read(provider), 0);
    });
  });
}
