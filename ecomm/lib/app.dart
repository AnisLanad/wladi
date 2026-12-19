import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/domain/auth_status.dart';
import 'features/auth/presentation/providers/auth_provider.dart';
import 'features/catalog/presentation/providers/catalog_providers.dart';
import 'features/notifications/presentation/providers/push_controller.dart';

class LajouziApp extends ConsumerStatefulWidget {
  const LajouziApp({super.key});

  @override
  ConsumerState<LajouziApp> createState() => _LajouziAppState();
}

class _LajouziAppState extends ConsumerState<LajouziApp> {
  final _messengerKey = GlobalKey<ScaffoldMessengerState>();

  @override
  void initState() {
    super.initState();
    // Notifications push (Module 10) : sans configuration Firebase, sans effet.
    Future.microtask(() => ref.read(pushControllerProvider.notifier).start());
  }

  /// Push reçu application ouverte : bannière ; notification touchée : deep-link.
  void _onPushEvent(PushEvent? event) {
    if (event == null) return;
    final target = event.message.target;
    final router = ref.read(appRouterProvider);
    switch (event) {
      case PushOpened():
        if (target != null) openNotificationTargetWith(router, target);
      case PushReceived(:final message):
        final text = [
          message.title,
          message.body,
        ].whereType<String>().where((part) => part.isNotEmpty).join(' — ');
        if (text.isEmpty) return;
        _messengerKey.currentState
          ?..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text(text),
              action: target == null
                  ? null
                  : SnackBarAction(
                      label: 'Voir',
                      onPressed: () =>
                          openNotificationTargetWith(router, target),
                    ),
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<PushEvent?>(
      pushControllerProvider,
      (_, next) => _onPushEvent(next),
    );
    // Connexion / déconnexion : l'accueil change (« Pour vos enfants »,
    // favoris) et doit être rechargé.
    ref.listen<AuthStatus>(authStatusProvider, (previous, next) {
      if (previous != null &&
          previous != AuthStatus.unknown &&
          previous != next) {
        ref.invalidate(homeFeedProvider);
      }
    });
    return MaterialApp.router(
      title: 'Wladi',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messengerKey,
      theme: AppTheme.light,
      themeMode: ThemeMode.light,
      routerConfig: ref.watch(appRouterProvider),
      locale: const Locale('fr'),
      supportedLocales: const [Locale('fr')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
    );
  }
}
