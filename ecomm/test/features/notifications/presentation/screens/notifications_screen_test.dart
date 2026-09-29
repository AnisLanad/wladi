import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/notifications/data/notifications_repository_impl.dart';
import 'package:ecomm/features/notifications/domain/notification_entities.dart';
import 'package:ecomm/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:ecomm/features/notifications/presentation/widgets/notification_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../notifications_fixtures.dart';

void main() {
  late MockNotificationsRepository repo;
  final opened = <NotificationTarget>[];

  Future<void> pump(WidgetTester tester, {int unread = 0}) async {
    await initializeDateFormatting('fr');
    tester.view.physicalSize = const Size(440, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    when(() => repo.unreadCount()).thenAnswer((_) async => unread);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          notificationsRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: NotificationsScreen(onOpenTarget: opened.add),
        ),
      ),
    );
  }

  setUp(() {
    repo = MockNotificationsRepository();
    opened.clear();
  });

  testWidgets('chargement : loader', (tester) async {
    final completer = Completer<NotificationPage>();
    when(
      () => repo.notifications(limit: any(named: 'limit')),
    ).thenAnswer((_) => completer.future);
    await pump(tester);
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsWidgets);
    completer.complete(notificationPage([]));
    await tester.pumpAndSettle();
  });

  testWidgets('vide : Aucune notification', (tester) async {
    when(
      () => repo.notifications(limit: any(named: 'limit')),
    ).thenAnswer((_) async => notificationPage([]));
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.text('Aucune notification'), findsOneWidget);
    expect(find.byKey(const Key('notifications-mark-all')), findsNothing);
  });

  testWidgets('erreur : message puis Reessayer recharge', (tester) async {
    var fail = true;
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer((
      _,
    ) async {
      if (fail) throw const NetworkFailure();
      return notificationPage([appNotification(title: 'Bienvenue')]);
    });
    await pump(tester);
    await tester.pumpAndSettle();
    expect(find.textContaining('Connexion impossible'), findsOneWidget);
    fail = false;
    await tester.tap(find.text('Réessayer'));
    await tester.pumpAndSettle();
    expect(find.text('Bienvenue'), findsOneWidget);
  });

  testWidgets('succes : cartes, points non lus, bouton tout marquer', (
    tester,
  ) async {
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
      (_) async => notificationPage([
        appNotification(id: 1, title: 'Commande confirmée'),
        appNotification(
          id: 2,
          title: 'Soldes',
          kind: NotificationKind.promo,
          data: const {'type': 'promo'},
          readAt: DateTime(2026, 9, 1),
        ),
      ], unread: 1),
    );
    await pump(tester, unread: 1);
    await tester.pumpAndSettle();
    expect(find.byType(NotificationCard), findsNWidgets(2));
    expect(find.byKey(const Key('notification-unread-dot')), findsOneWidget);
    expect(find.byKey(const Key('notifications-mark-all')), findsOneWidget);
    expect(find.text('Tout marquer comme lu'), findsOneWidget);
  });

  testWidgets('tap : marque lue et ouvre la cible', (tester) async {
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
      (_) async => notificationPage([
        appNotification(id: 1, title: 'Commande confirmée'),
      ], unread: 1),
    );
    when(() => repo.markRead(1)).thenAnswer(
      (_) async => appNotification(id: 1, readAt: DateTime(2026, 9, 2)),
    );
    await pump(tester, unread: 1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Commande confirmée'));
    await tester.pumpAndSettle();
    verify(() => repo.markRead(1)).called(1);
    expect(opened, [const OrderTarget('o1')]);
    expect(find.byKey(const Key('notification-unread-dot')), findsNothing);
    expect(find.byKey(const Key('notifications-mark-all')), findsNothing);
  });

  testWidgets('tap sans cible : pas de navigation', (tester) async {
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
      (_) async => notificationPage([
        appNotification(
          id: 1,
          title: 'Info',
          kind: NotificationKind.system,
          data: const {},
        ),
      ], unread: 1),
    );
    when(() => repo.markRead(1)).thenAnswer((_) async => appNotification());
    await pump(tester, unread: 1);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Info'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
  });

  testWidgets('tout marquer comme lu', (tester) async {
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
      (_) async => notificationPage([
        appNotification(id: 1),
        appNotification(id: 2, title: 'Autre'),
      ], unread: 2),
    );
    when(() => repo.markAllRead()).thenAnswer((_) async => 2);
    await pump(tester, unread: 2);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notifications-mark-all')));
    await tester.pumpAndSettle();
    verify(() => repo.markAllRead()).called(1);
    expect(find.byKey(const Key('notification-unread-dot')), findsNothing);
    expect(find.byKey(const Key('notifications-mark-all')), findsNothing);
  });

  testWidgets('tout marquer : echec -> message, points conserves', (
    tester,
  ) async {
    when(() => repo.notifications(limit: any(named: 'limit'))).thenAnswer(
      (_) async => notificationPage([appNotification(id: 1)], unread: 1),
    );
    when(() => repo.markAllRead()).thenThrow(const NetworkFailure());
    await pump(tester, unread: 1);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('notifications-mark-all')));
    await tester.pumpAndSettle();
    expect(find.text('Impossible de tout marquer comme lu.'), findsOneWidget);
    expect(find.byKey(const Key('notification-unread-dot')), findsOneWidget);
  });
}
