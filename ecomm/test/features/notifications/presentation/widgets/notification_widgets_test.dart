import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/catalog/presentation/widgets/catalog_header.dart';
import 'package:ecomm/features/notifications/domain/notification_entities.dart';
import 'package:ecomm/features/notifications/presentation/widgets/notification_card.dart';
import 'package:ecomm/shared/widgets/app_logo.dart';
import 'package:ecomm/shared/widgets/badged_icon.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import '../../notifications_fixtures.dart';

Widget host(Widget child) => MaterialApp(
  theme: AppTheme.light,
  home: Scaffold(body: child),
);

void main() {
  setUpAll(() => initializeDateFormatting('fr'));

  group('relativeTime', () {
    final now = DateTime(2026, 9, 10, 12);

    test('a l\'instant', () {
      expect(
        relativeTime(now.subtract(const Duration(seconds: 20)), now: now),
        'À l’instant',
      );
    });

    test('minutes', () {
      expect(
        relativeTime(now.subtract(const Duration(minutes: 5)), now: now),
        'Il y a 5 min',
      );
      expect(
        relativeTime(now.subtract(const Duration(minutes: 59)), now: now),
        'Il y a 59 min',
      );
    });

    test('heures', () {
      expect(
        relativeTime(now.subtract(const Duration(hours: 3)), now: now),
        'Il y a 3 h',
      );
    });

    test('hier', () {
      expect(
        relativeTime(now.subtract(const Duration(hours: 30)), now: now),
        'Hier',
      );
    });

    test('jours', () {
      expect(
        relativeTime(now.subtract(const Duration(days: 4)), now: now),
        'Il y a 4 jours',
      );
    });

    test('au-dela d\'une semaine : date formatee', () {
      final text = relativeTime(
        now.subtract(const Duration(days: 20)),
        now: now,
      );
      expect(text, isNot(startsWith('Il y a')));
      expect(text, contains('2026'));
    });
  });

  group('NotificationCard', () {
    testWidgets('non lue : titre, message, date, pastille', (tester) async {
      await tester.pumpWidget(
        host(
          NotificationCard(
            notification: appNotification(
              title: 'Expédiée',
              body: 'Votre colis part',
            ),
          ),
        ),
      );
      expect(find.text('Expédiée'), findsOneWidget);
      expect(find.text('Votre colis part'), findsOneWidget);
      expect(find.textContaining('Il y a'), findsOneWidget);
      expect(find.byKey(const Key('notification-unread-dot')), findsOneWidget);
    });

    testWidgets('lue : pas de pastille ; message vide non affiche', (
      tester,
    ) async {
      await tester.pumpWidget(
        host(
          NotificationCard(
            notification: appNotification(body: '', readAt: DateTime.now()),
          ),
        ),
      );
      expect(find.byKey(const Key('notification-unread-dot')), findsNothing);
    });

    testWidgets('onTap appele', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        host(
          NotificationCard(
            notification: appNotification(),
            onTap: () => taps++,
          ),
        ),
      );
      await tester.tap(find.byType(NotificationCard));
      expect(taps, 1);
    });

    test('une icone par type', () {
      final icons = {for (final k in NotificationKind.values) iconFor(k)};
      expect(icons, hasLength(NotificationKind.values.length));
    });
  });

  group('BadgedIcon', () {
    testWidgets('0 : pastille masquee', (tester) async {
      await tester.pumpWidget(
        host(const BadgedIcon(icon: Icons.notifications, count: 0)),
      );
      expect(find.text('0'), findsNothing);
      expect(tester.widget<Badge>(find.byType(Badge)).isLabelVisible, isFalse);
    });

    testWidgets('compteur affiche', (tester) async {
      await tester.pumpWidget(
        host(const BadgedIcon(icon: Icons.notifications, count: 4)),
      );
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('9 -> 9, 10 -> 9+', (tester) async {
      await tester.pumpWidget(
        host(const BadgedIcon(icon: Icons.notifications, count: 9)),
      );
      expect(find.text('9'), findsOneWidget);
      await tester.pumpWidget(
        host(const BadgedIcon(icon: Icons.notifications, count: 10)),
      );
      expect(find.text('9+'), findsOneWidget);
    });
  });

  group('CatalogHeader', () {
    CatalogHeader header(int unread) => CatalogHeader(
      onFavorites: () {},
      onNotifications: () {},
      onSearch: () {},
      onImageSearch: () {},
      unreadNotifications: unread,
    );

    testWidgets('sans non lues : tooltip simple', (tester) async {
      await tester.pumpWidget(host(header(0)));
      expect(find.byTooltip('Notifications'), findsOneWidget);
    });

    testWidgets('avec non lues : tooltip et pastille', (tester) async {
      await tester.pumpWidget(host(header(3)));
      expect(find.byTooltip('Notifications (3 non lues)'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
    });

    testWidgets('affiche le logo et plus le texte Ecom / Wladi', (
      tester,
    ) async {
      await tester.pumpWidget(host(header(0)));
      expect(find.byType(AppLogo), findsOneWidget);
      expect(find.text('Ecom'), findsNothing);
    });

    testWidgets('callbacks favoris, notifications et recherche', (
      tester,
    ) async {
      final calls = <String>[];
      await tester.pumpWidget(
        host(
          CatalogHeader(
            onFavorites: () => calls.add('fav'),
            onNotifications: () => calls.add('notif'),
            onSearch: () => calls.add('search'),
            onImageSearch: () => calls.add('image'),
          ),
        ),
      );
      await tester.tap(find.byTooltip('Favoris'));
      await tester.tap(find.byTooltip('Notifications'));
      await tester.tap(find.byTooltip('Rechercher'));
      await tester.tap(find.byTooltip('Recherche par image'));
      expect(calls, ['fav', 'notif', 'search', 'image']);
    });
  });
}
