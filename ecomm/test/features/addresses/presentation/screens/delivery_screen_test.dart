import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/addresses_repository.dart';
import 'package:ecomm/features/addresses/domain/shipping_entities.dart';
import 'package:ecomm/features/addresses/presentation/providers/delivery_selection_provider.dart';
import 'package:ecomm/features/addresses/presentation/screens/delivery_screen.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/app_text_field.dart';
import 'package:ecomm/shared/widgets/radio_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../addresses_fixtures.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

class MockShippingRepository extends Mock implements ShippingRepository {}

const desks = [
  Stopdesk(
    id: 1,
    name: 'Bureau Alger Centre',
    address: '1 rue A',
    commune: 'Alger',
  ),
  Stopdesk(id: 2, name: 'Bureau Hydra', address: '2 rue B', commune: 'Hydra'),
];

void main() {
  late MockAddressesRepository repo;
  late MockShippingRepository shipping;
  late ProviderContainer container;
  var continued = 0;

  setUp(() {
    repo = MockAddressesRepository();
    shipping = MockShippingRepository();
    continued = 0;
    when(() => repo.addresses()).thenAnswer(
      (_) async => [
        addr('a', isDefault: true),
        addr('b', wilaya: oran, firstName: 'Sara'),
      ],
    );
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) async => quoteOf());
    when(
      () => shipping.stopdesks(any()),
    ).thenAnswer((_) async => const StopdeskList(items: [], available: false));
  });

  Future<void> pump(
    WidgetTester tester, {
    double? subtotal = 3000,
    bool settle = true,
  }) async {
    tester.view.physicalSize = const Size(440, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) =>
              DeliveryScreen(subtotal: subtotal, onContinue: () => continued++),
        ),
        GoRoute(
          name: AppRoutes.addresses,
          path: '/addresses',
          builder: (_, state) => Scaffold(
            body: Column(
              children: [
                Text('PAGE ADRESSES ${state.uri.queryParameters}'),
                Builder(
                  builder: (context) => ElevatedButton(
                    onPressed: () => context.pop(addr('b', wilaya: oran)),
                    child: const Text('CHOISIR B'),
                  ),
                ),
              ],
            ),
          ),
        ),
        GoRoute(
          name: AppRoutes.checkoutAddress,
          path: '/checkout/address',
          builder: (_, state) => Scaffold(
            body: Text('PAGE CHECKOUT ADDRESS ${state.uri.queryParameters}'),
          ),
        ),
      ],
    );
    final scope = ProviderScope(
      overrides: [
        authStatusProvider.overrideWithValue(AuthStatus.authenticated),
        addressesRepositoryProvider.overrideWithValue(repo),
        shippingRepositoryProvider.overrideWithValue(shipping),
      ],
      child: Consumer(
        builder: (context, ref, _) {
          container = ProviderScope.containerOf(context);
          return MaterialApp.router(
            theme: AppTheme.light,
            routerConfig: router,
          );
        },
      ),
    );
    await tester.pumpWidget(scope);
    if (settle) {
      await tester.pumpAndSettle();
    } else {
      await tester.pump();
      await tester.pump();
    }
  }

  testWidgets('adresse par défaut, deux modes avec tarifs et délais', (
    t,
  ) async {
    await pump(t);
    expect(find.text('Livraison & paiement'), findsOneWidget);
    expect(find.text('Amine Benali'), findsOneWidget);
    expect(find.text('Livraison à domicile'), findsOneWidget);
    expect(find.text('Retrait en bureau Yalidine'), findsOneWidget);
    expect(find.text('600 DA'), findsOneWidget);
    expect(find.text('400 DA'), findsOneWidget);
    expect(find.textContaining('2–4 jours ouvrés'), findsOneWidget);
    expect(find.textContaining('2–3 jours ouvrés'), findsOneWidget);
    expect(find.text(DeliveryScreen.trackingNote), findsOneWidget);
    verify(() => shipping.quote(16, subtotal: 3000)).called(1);
  });

  testWidgets(
    'livraison offerte : badge « Offerte » et pas de rappel du seuil',
    (t) async {
      when(
        () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
      ).thenAnswer((_) async => quoteOf(free: true, freeFrom: 2500));
      await pump(t);
      expect(find.text('Offerte'), findsNWidgets(2));
      expect(find.text('600 DA'), findsNothing);
      expect(find.textContaining('Livraison offerte dès'), findsNothing);
    },
  );

  testWidgets('sous le seuil : rappel « Livraison offerte dès … »', (t) async {
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) async => quoteOf(freeFrom: 5000));
    await pump(t);
    expect(find.text('Livraison offerte dès 5000 DA d’achat.'), findsOneWidget);
  });

  testWidgets('chargement du devis : Continuer désactivé', (t) async {
    final completer = Completer<ShippingQuote>();
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) => completer.future);
    await pump(t, settle: false);
    // Le loader tourne encore : le bouton doit être inactif
    final button = t.widget<AppButton>(
      find.widgetWithText(AppButton, 'Continuer'),
    );
    expect(button.onPressed, isNull);
    completer.complete(quoteOf());
    await t.pumpAndSettle();
    expect(
      t
          .widget<AppButton>(find.widgetWithText(AppButton, 'Continuer'))
          .onPressed,
      isNotNull,
    );
  });

  testWidgets('choix du mode met à jour la sélection', (t) async {
    await pump(t);
    expect(container.read(deliverySelectionProvider).mode, DeliveryMode.home);
    await t.tap(find.text('Retrait en bureau Yalidine'));
    await t.pumpAndSettle();
    expect(
      container.read(deliverySelectionProvider).mode,
      DeliveryMode.stopdesk,
    );
    final cards = t.widgetList<RadioCard>(find.byType(RadioCard)).toList();
    expect(cards[0].selected, isFalse);
    expect(cards[1].selected, isTrue);
  });

  testWidgets('Continuer : enregistre l\'adresse et appelle onContinue', (
    t,
  ) async {
    await pump(t);
    await t.tap(find.widgetWithText(AppButton, 'Continuer'));
    await t.pump();
    expect(continued, 1);
    expect(container.read(deliverySelectionProvider).addressId, 'a');
  });

  testWidgets('422 WILAYA_NOT_DELIVERED : alerte, Continuer désactivé', (
    t,
  ) async {
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer(
      (_) async => throw const BusinessFailure(
        'Non livrée',
        code: 'WILAYA_NOT_DELIVERED',
      ),
    );
    await pump(t);
    expect(find.text('Wilaya non livrée'), findsOneWidget);
    expect(find.textContaining('Alger'), findsWidgets);
    expect(find.byType(RadioCard), findsNothing);
    expect(
      t
          .widget<AppButton>(find.widgetWithText(AppButton, 'Continuer'))
          .onPressed,
      isNull,
    );
  });

  testWidgets('autre erreur de devis : état d\'erreur avec Réessayer', (
    t,
  ) async {
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) async => throw const NetworkFailure());
    await pump(t);
    expect(find.text('Réessayer'), findsOneWidget);
    when(
      () => shipping.quote(any(), subtotal: any(named: 'subtotal')),
    ).thenAnswer((_) async => quoteOf());
    await t.tap(find.text('Réessayer'));
    await t.pumpAndSettle();
    expect(find.byType(RadioCard), findsNWidgets(2));
  });

  group('stop-desk', () {
    testWidgets(
      'Yalidine non connecté : encart « confirmé lors de l\'appel », non bloquant',
      (t) async {
        await pump(t);
        await t.tap(find.text('Retrait en bureau Yalidine'));
        await t.pumpAndSettle();
        expect(
          find.textContaining('vous sera confirmé lors de l’appel'),
          findsOneWidget,
        );
        expect(
          find.byWidgetPredicate(
            (w) => w is AppTextField && w.label == 'Bureau Yalidine',
          ),
          findsNothing,
        );
        expect(
          t
              .widget<AppButton>(find.widgetWithText(AppButton, 'Continuer'))
              .onPressed,
          isNotNull,
        );
      },
    );

    testWidgets('bureaux disponibles : choix obligatoire avant Continuer', (
      t,
    ) async {
      when(() => shipping.stopdesks(16)).thenAnswer(
        (_) async => const StopdeskList(items: desks, available: true),
      );
      await pump(t);
      await t.tap(find.text('Retrait en bureau Yalidine'));
      await t.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is AppTextField && w.label == 'Bureau Yalidine',
        ),
        findsOneWidget,
      );
      expect(
        t
            .widget<AppButton>(find.widgetWithText(AppButton, 'Continuer'))
            .onPressed,
        isNull,
      );

      await t.tap(find.text('Choisir un bureau à Alger'));
      await t.pumpAndSettle();
      expect(find.text('Bureaux Yalidine — Alger'), findsOneWidget);
      await t.tap(find.text('Bureau Hydra'));
      await t.pumpAndSettle();

      expect(container.read(deliverySelectionProvider).stopdeskId, 2);
      expect(
        container.read(deliverySelectionProvider).stopdeskName,
        'Bureau Hydra',
      );
      expect(find.text('Bureau Hydra'), findsOneWidget);
      await t.tap(find.widgetWithText(AppButton, 'Continuer'));
      await t.pump();
      expect(continued, 1);
    });

    testWidgets('liste vide malgré available : non bloquant', (t) async {
      when(
        () => shipping.stopdesks(16),
      ).thenAnswer((_) async => const StopdeskList(items: [], available: true));
      await pump(t);
      await t.tap(find.text('Retrait en bureau Yalidine'));
      await t.pumpAndSettle();
      expect(find.textContaining('lors de l’appel'), findsOneWidget);
      expect(
        t
            .widget<AppButton>(find.widgetWithText(AppButton, 'Continuer'))
            .onPressed,
        isNotNull,
      );
    });

    testWidgets('erreur de chargement des bureaux : encart, non bloquant', (
      t,
    ) async {
      when(
        () => shipping.stopdesks(16),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await pump(t);
      await t.tap(find.text('Retrait en bureau Yalidine'));
      await t.pumpAndSettle();
      expect(find.textContaining('lors de l’appel'), findsOneWidget);
    });
  });

  group('adresse', () {
    testWidgets(
      '« Changer d\'adresse » ouvre la sélection et applique le choix',
      (t) async {
        await pump(t);
        await t.tap(find.text('Changer d’adresse'));
        await t.pumpAndSettle();
        expect(find.textContaining('select: 1'), findsOneWidget);
        expect(find.textContaining('selected: a'), findsOneWidget);
        await t.tap(find.text('CHOISIR B'));
        await t.pumpAndSettle();
        expect(container.read(deliverySelectionProvider).addressId, 'b');
        verify(() => shipping.quote(31, subtotal: 3000)).called(1);
      },
    );

    testWidgets('changer d\'adresse remet le bureau choisi à null', (t) async {
      when(() => shipping.stopdesks(any())).thenAnswer(
        (_) async => const StopdeskList(items: desks, available: true),
      );
      await pump(t);
      container.read(deliverySelectionProvider.notifier)
        ..selectAddress('a')
        ..selectMode(DeliveryMode.stopdesk)
        ..selectStopdesk(desks.first);
      await t.pumpAndSettle();
      await t.tap(find.text('Changer d’adresse'));
      await t.pumpAndSettle();
      await t.tap(find.text('CHOISIR B'));
      await t.pumpAndSettle();
      expect(container.read(deliverySelectionProvider).stopdeskId, isNull);
    });

    testWidgets('sélection existante : adresse correspondante affichée', (
      t,
    ) async {
      await pump(t);
      container.read(deliverySelectionProvider.notifier).selectAddress('b');
      await t.pumpAndSettle();
      expect(find.text('Sara Benali'), findsOneWidget);
    });

    testWidgets('carnet vide : invitation à ajouter (sous-total conservé)', (
      t,
    ) async {
      when(() => repo.addresses()).thenAnswer((_) async => []);
      await pump(t, subtotal: 1234.5);
      expect(find.text('Aucune adresse de livraison'), findsOneWidget);
      await t.tap(find.text('Ajouter une adresse'));
      await t.pumpAndSettle();
      expect(find.textContaining('subtotal: 1234.50'), findsOneWidget);
    });

    testWidgets('erreur de chargement des adresses : Réessayer', (t) async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await pump(t);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}
