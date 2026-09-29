import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/domain/auth_status.dart';
import '../../auth/presentation/providers/auth_provider.dart';
import 'notifications_repository_impl.dart';

/// Nombre de notifications non lues (badge de la cloche, Accueil / Catégories).
///
/// Exposé par la couche `data` pour être lu par l'en-tête du catalogue sans
/// importer la présentation de la feature (même exception que les modules 4-6).
class UnreadNotificationsNotifier extends Notifier<int> {
  @override
  int build() {
    final status = ref.watch(authStatusProvider);
    if (status != AuthStatus.authenticated) return 0;
    Future.microtask(refresh);
    return 0;
  }

  /// Recharge le compteur ; une erreur réseau garde la valeur courante.
  Future<void> refresh() async {
    if (ref.read(authStatusProvider) != AuthStatus.authenticated) return;
    try {
      final count = await ref
          .read(notificationsRepositoryProvider)
          .unreadCount();
      state = count;
    } catch (_) {}
  }

  void set(int count) => state = count < 0 ? 0 : count;

  void decrement() => set(state - 1);
}

final unreadNotificationsProvider =
    NotifierProvider<UnreadNotificationsNotifier, int>(
      UnreadNotificationsNotifier.new,
    );
