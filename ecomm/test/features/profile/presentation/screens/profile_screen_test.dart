import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/presentation/providers/profile_providers.dart';
import 'package:ecomm/features/profile/presentation/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;

  setUp(() {
    repository = MockProfileRepository();
    when(repository.summary).thenAnswer(
      (_) async => const ProfileSummary(orders: 7, cart: 1, favorites: 2),
    );
  });

  testWidgets('affiche nom, téléphone et compteurs', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara),
      repository: repository,
    );
    expect(find.text('Sara Ali'), findsOneWidget);
    expect(find.text('0555123456'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);
    expect(find.text('2'), findsOneWidget);
    expect(find.text('Commandes'), findsOneWidget);
  });

  testWidgets('cartCount / favoritesCount (état local) priment sur l\'API', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara, cartCount: 9, favoritesCount: 8),
      repository: repository,
    );
    expect(find.text('9'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
  });

  testWidgets('profileSummaryProvider surchargé', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara),
      repository: repository,
      overrides: [
        profileSummaryProvider.overrideWith(
          (ref) async => const ProfileSummary(orders: 42),
        ),
      ],
    );
    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('sans téléphone : l\'email est affiché ; sans nom : email', (
    tester,
  ) async {
    await pumpScreen(
      tester,
      const ProfileScreen(
        user: User(id: 'u', email: 'a@b.co'),
      ),
      repository: repository,
    );
    expect(find.text('a@b.co'), findsNWidgets(2));
  });

  testWidgets('compteurs "–" tant que l\'API n\'a pas répondu / a échoué', (
    tester,
  ) async {
    when(repository.summary).thenAnswer((_) async => throw Exception('x'));
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara),
      repository: repository,
    );
    expect(find.text('–'), findsNWidgets(3));
  });

  testWidgets('user null : écran rendu sans planter', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: null),
      repository: repository,
    );
    expect(find.text('Modifier le profil'), findsOneWidget);
  });

  testWidgets('les entrées du menu appellent leurs callbacks', (tester) async {
    final taps = <String>[];
    await pumpScreen(
      tester,
      ProfileScreen(
        user: sara,
        onEditProfile: () => taps.add('edit'),
        onOpenFavorites: () => taps.add('fav'),
        onOpenPurchases: () => taps.add('purchases'),
        onOpenOffers: () => taps.add('offers'),
        onOpenNotifications: () => taps.add('notifs'),
        onOpenSettings: () => taps.add('settings'),
      ),
      repository: repository,
    );
    for (final key in [
      'profile-edit',
      'profile-favorites',
      'profile-purchases',
      'profile-offers',
      'profile-notifications',
      'profile-settings',
    ]) {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
    }
    expect(taps, ['edit', 'fav', 'purchases', 'offers', 'notifs', 'settings']);
  });

  testWidgets('« Offres et codes promo » présent dans le menu', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara),
      repository: repository,
    );
    expect(find.byKey(const Key('profile-offers')), findsOneWidget);
    expect(find.text('Offres et codes promo'), findsOneWidget);
  });

  testWidgets('pull-to-refresh appelle onRefresh et recharge les compteurs', (
    tester,
  ) async {
    var refreshed = 0;
    await pumpScreen(
      tester,
      ProfileScreen(user: sara, onRefresh: () async => refreshed++),
      repository: repository,
    );
    await tester.drag(find.byType(ListView), const Offset(0, 1200));
    await tester.pumpAndSettle();
    expect(refreshed, 1);
    verify(repository.summary).called(2);
  });

  testWidgets('Module 14 : entrées Mes enfants / Centres d\'intérêt', (
    tester,
  ) async {
    var children = 0;
    var interests = 0;
    await pumpScreen(
      tester,
      ProfileScreen(
        user: sara,
        onOpenChildren: () => children++,
        onOpenInterests: () => interests++,
      ),
      repository: repository,
    );
    await tester.tap(find.byKey(const Key('profile-children')));
    await tester.tap(find.byKey(const Key('profile-interests')));
    expect(children, 1);
    expect(interests, 1);
  });

  testWidgets('Module 14 : entrées masquées sans callbacks', (tester) async {
    await pumpScreen(
      tester,
      const ProfileScreen(user: sara),
      repository: repository,
    );
    expect(find.text('Mes enfants'), findsNothing);
    expect(find.text('Centres d’intérêt'), findsNothing);
  });
}
