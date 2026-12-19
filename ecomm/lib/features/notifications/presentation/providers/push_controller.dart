import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/auth_status.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../data/notifications_repository_impl.dart';
import '../../data/push/firebase_push_service.dart';
import '../../data/unread_notifications_provider.dart';
import '../../domain/notification_entities.dart';
import 'notifications_providers.dart';

/// Événement push à traiter par l'application (bannière ou navigation).
sealed class PushEvent {
  const PushEvent(this.message);

  final PushMessage message;
}

/// Message reçu application ouverte : bannière in-app.
final class PushReceived extends PushEvent {
  const PushReceived(super.message);
}

/// Notification touchée (arrière-plan ou lancement) : deep-link.
final class PushOpened extends PushEvent {
  const PushOpened(super.message);
}

/// Branche Firebase Cloud Messaging sur la session :
/// - connecté : autorisation, enregistrement du jeton (`POST /api/devices`),
///   renouvellement du jeton ;
/// - message au premier plan : compteur / liste rafraîchis + [PushReceived] ;
/// - notification touchée : [PushOpened] (navigation par l'application).
///
/// L'état est le dernier événement ; l'application l'écoute avec `ref.listen`.
class PushController extends Notifier<PushEvent?> {
  final _subscriptions = <StreamSubscription<Object?>>[];
  bool _started = false;
  String? _registeredToken;

  @override
  PushEvent? build() {
    ref.onDispose(() {
      for (final sub in _subscriptions) {
        sub.cancel();
      }
    });
    return null;
  }

  /// Démarre l'écoute (une seule fois, au lancement de l'application).
  Future<void> start() async {
    if (_started) return;
    _started = true;
    final service = ref.read(pushServiceProvider);
    if (!await service.initialize()) return;

    _subscriptions
      ..add(service.onForegroundMessage.listen(_onForeground))
      ..add(service.onMessageOpened.listen((m) => state = PushOpened(m)))
      ..add(service.onTokenRefresh.listen(_register));

    ref.listen<AuthStatus>(authStatusProvider, (previous, next) {
      if (next == AuthStatus.authenticated) {
        unawaited(_registerCurrentDevice());
      } else if (next == AuthStatus.unauthenticated &&
          previous == AuthStatus.authenticated) {
        // Session expirée : le jeton ne doit plus recevoir les push du compte.
        _registeredToken = null;
        unawaited(_safely(service.deleteToken));
      }
    });
    if (ref.read(authStatusProvider) == AuthStatus.authenticated) {
      await _registerCurrentDevice();
    }

    final initial = await service.initialMessage();
    if (initial != null) state = PushOpened(initial);
  }

  void _onForeground(PushMessage message) {
    unawaited(ref.read(unreadNotificationsProvider.notifier).refresh());
    ref.invalidate(notificationsListProvider);
    state = PushReceived(message);
  }

  /// Écran « Activer les notifications » du parcours Wladi (Module 14) :
  /// demande l'autorisation système puis enregistre l'appareil.
  Future<void> enable() async {
    if (ref.read(authStatusProvider) != AuthStatus.authenticated) return;
    await _registerCurrentDevice();
  }

  Future<void> _registerCurrentDevice() async {
    final service = ref.read(pushServiceProvider);
    await _safely(service.requestPermission);
    final token = await service.token();
    if (token != null) await _register(token);
  }

  Future<void> _register(String token) async {
    if (ref.read(authStatusProvider) != AuthStatus.authenticated) return;
    try {
      await ref
          .read(notificationsRepositoryProvider)
          .registerDevice(
            token: token,
            platform: ref.read(pushServiceProvider).platform,
          );
      _registeredToken = token;
    } catch (error) {
      debugPrint('Enregistrement du jeton push impossible : $error');
    }
  }

  /// À appeler **avant** la déconnexion : retire le jeton côté API puis
  /// l'invalide localement. Les erreurs sont ignorées.
  ///
  /// [remote] faux après la suppression du compte : l'API a déjà retiré les
  /// appareils et révoqué la session, un appel serait refusé (401) et
  /// déclencherait la redirection « session expirée ».
  Future<void> unregister({bool remote = true}) async {
    final service = ref.read(pushServiceProvider);
    final token = remote ? _registeredToken ?? await service.token() : null;
    if (token != null) {
      await _safely(
        () => ref.read(notificationsRepositoryProvider).unregisterDevice(token),
      );
    }
    _registeredToken = null;
    await _safely(service.deleteToken);
  }

  Future<void> _safely(Future<Object?> Function() action) async {
    try {
      await action();
    } catch (_) {}
  }
}

final pushControllerProvider = NotifierProvider<PushController, PushEvent?>(
  PushController.new,
);
