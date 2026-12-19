import 'dart:async';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/addresses/data/addresses_repository_impl.dart';
import 'package:ecomm/features/addresses/domain/address_entities.dart';
import 'package:ecomm/features/addresses/domain/addresses_repository.dart';
import 'package:ecomm/features/addresses/presentation/screens/address_form_screen.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:ecomm/shared/widgets/app_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

import '../../addresses_fixtures.dart';

class MockAddressesRepository extends Mock implements AddressesRepository {}

class MockShippingRepository extends Mock implements ShippingRepository {}

void main() {
  group('validateurs', () {
    test('validateDzPhone : formats acceptés', () {
      expect(validateDzPhone('550 12 34 56'), isNull);
      expect(validateDzPhone('0550123456'), isNull);
      expect(validateDzPhone('550.12.34.56'), isNull);
      expect(validateDzPhone('550-12-34-56'), isNull);
      expect(validateDzPhone('212345678'), isNull); // fixe
    });

    test('validateDzPhone : refus', () {
      expect(validateDzPhone(''), isNotNull);
      expect(validateDzPhone(null), isNotNull);
      expect(validateDzPhone('55012345'), isNotNull); // trop court
      expect(validateDzPhone('5501234567'), isNotNull); // trop long
      expect(validateDzPhone('850123456'), isNotNull); // préfixe 8
      expect(validateDzPhone('abcdefghi'), isNotNull);
    });

    test('validatePostcode', () {
      expect(validatePostcode('16000'), isNull);
      expect(validatePostcode(' 16000 '), isNull);
      expect(validatePostcode(''), isNotNull);
      expect(validatePostcode('1600'), isNotNull);
      expect(validatePostcode('160000'), isNotNull);
      expect(validatePostcode('16a00'), isNotNull);
    });

    test('localPhone', () {
      expect(localPhone('+213550123456'), '550123456');
      expect(localPhone('0550123456'), '550123456');
      expect(localPhone('550123456'), '550123456');
    });
  });

  late MockAddressesRepository repo;
  late MockShippingRepository shipping;
  Address? saved;

  setUpAll(() {
    registerFallbackValue(
      const AddressDraft(
        firstName: '',
        lastName: '',
        phone: '',
        wilayaCode: 0,
        communeId: 0,
        postcode: '',
        street: '',
      ),
    );
  });

  setUp(() {
    repo = MockAddressesRepository();
    shipping = MockShippingRepository();
    saved = null;
    when(
      () => repo.addresses(),
    ).thenAnswer((_) async => [addr('e1', isDefault: true)]);
    when(
      () => shipping.wilayas(),
    ).thenAnswer((_) async => [alger, oran, adrar]);
    when(
      () => shipping.communes(16),
    ).thenAnswer((_) async => [babEzzouar, hydra]);
    when(
      () => shipping.communes(31),
    ).thenAnswer((_) async => [const Commune(id: 3101, name: 'Oran Centre')]);
  });

  Future<void> pump(
    WidgetTester tester, {
    String? addressId,
    bool forCheckout = false,
    bool withCallback = false,
  }) async {
    tester.view.physicalSize = const Size(440, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final router = GoRouter(
      routes: [
        GoRoute(
          path: '/',
          builder: (_, _) => Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => context.push('/form'),
                child: const Text('OUVRIR'),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/form',
          builder: (_, _) => AddressFormScreen(
            addressId: addressId,
            forCheckout: forCheckout,
            onSaved: withCallback ? (a) => saved = a : null,
          ),
        ),
      ],
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authStatusProvider.overrideWithValue(AuthStatus.authenticated),
          addressesRepositoryProvider.overrideWithValue(repo),
          shippingRepositoryProvider.overrideWithValue(shipping),
        ],
        child: MaterialApp.router(theme: AppTheme.light, routerConfig: router),
      ),
    );
    await tester.tap(find.text('OUVRIR'));
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((w) => w is AppTextField && w.label == label),
    matching: find.byType(TextFormField),
  );

  Future<void> type(WidgetTester t, String label, String text) async {
    await t.ensureVisible(field(label));
    await t.enterText(field(label), text);
  }

  Future<void> pick(WidgetTester t, String label, String option) async {
    await t.ensureVisible(field(label));
    await t.tap(field(label));
    await t.pumpAndSettle();
    await t.tap(find.text(option));
    await t.pumpAndSettle();
  }

  Future<void> fillValid(WidgetTester t) async {
    await type(t, 'Prénom', 'Amine');
    await type(t, 'Nom', 'Benali');
    await type(t, 'Téléphone', '550 12 34 56');
    await pick(t, 'Wilaya', '16 - Alger');
    await pick(t, 'Commune', 'Hydra');
    await type(t, 'Code postal', '16000');
    await type(t, 'Rue', '12 rue Didouche');
  }

  Future<void> submit(WidgetTester t, {String label = 'Enregistrer'}) async {
    final button = find.widgetWithText(AppButton, label);
    await t.tap(button);
    await t.pumpAndSettle();
  }

  testWidgets('création : rendu du formulaire, pays verrouillé', (t) async {
    await pump(t);
    expect(find.text('Nouvelle adresse'), findsOneWidget);
    expect(find.text('Enregistrer'), findsOneWidget);
    final country = t.widget<TextFormField>(field('Pays'));
    expect(country.enabled, isFalse);
    expect(find.text('Algérie'), findsOneWidget);
    expect(find.text('DZ +213 | '), findsOneWidget);
    expect(find.text('Choisissez d’abord une wilaya'), findsOneWidget);
  });

  testWidgets('soumission vide : erreurs de validation, aucun appel', (
    t,
  ) async {
    await pump(t);
    await submit(t);
    expect(find.text('Choisissez une wilaya'), findsOneWidget);
    expect(find.text('Choisissez une commune'), findsOneWidget);
    verifyNever(() => repo.create(any()));
  });

  testWidgets('téléphone et code postal invalides : messages de champ', (
    t,
  ) async {
    await pump(t);
    await type(t, 'Téléphone', '123');
    await type(t, 'Code postal', '12');
    await submit(t);
    expect(find.text('Numéro invalide (ex. 550 12 34 56)'), findsOneWidget);
    expect(find.text('Le code postal comporte 5 chiffres'), findsOneWidget);
  });

  testWidgets('wilayas exclues non proposées dans la liste', (t) async {
    await pump(t);
    await t.tap(field('Wilaya'));
    await t.pumpAndSettle();
    expect(find.text('16 - Alger'), findsOneWidget);
    expect(find.text('31 - Oran'), findsOneWidget);
    expect(find.text('01 - Adrar'), findsNothing);
  });

  testWidgets('commune sans wilaya : message', (t) async {
    await pump(t);
    await t.ensureVisible(field('Commune'));
    await t.tap(field('Commune'));
    await t.pumpAndSettle();
    expect(find.text('Choisissez d’abord une wilaya.'), findsOneWidget);
  });

  testWidgets('changer de wilaya vide la commune', (t) async {
    await pump(t);
    await pick(t, 'Wilaya', '16 - Alger');
    await pick(t, 'Commune', 'Hydra');
    expect(find.text('Hydra'), findsOneWidget);
    await pick(t, 'Wilaya', '31 - Oran');
    expect(find.text('Hydra'), findsNothing);
    expect(find.text('Choisir une commune'), findsOneWidget);
  });

  testWidgets('succès : envoie le brouillon (+213), message et retour', (
    t,
  ) async {
    when(() => repo.create(any())).thenAnswer((_) async => addr('n'));
    await pump(t);
    await fillValid(t);
    await submit(t);
    final draft =
        verify(() => repo.create(captureAny())).captured.single as AddressDraft;
    expect(draft.phone, '+213550123456');
    expect(draft.wilayaCode, 16);
    expect(draft.communeId, 1602);
    expect(draft.postcode, '16000');
    expect(draft.isDefault, isFalse);
    expect(find.text('Adresse enregistrée.'), findsOneWidget);
    expect(find.text('OUVRIR'), findsOneWidget); // retour à l'écran précédent
  });

  testWidgets('interrupteur « par défaut » envoyé dans le brouillon', (
    t,
  ) async {
    when(() => repo.create(any())).thenAnswer((_) async => addr('n'));
    await pump(t);
    await fillValid(t);
    await t.ensureVisible(find.byType(SwitchListTile));
    await t.tap(find.byType(SwitchListTile));
    await t.pump();
    await submit(t);
    final draft =
        verify(() => repo.create(captureAny())).captured.single as AddressDraft;
    expect(draft.isDefault, isTrue);
  });

  testWidgets('mode checkout : bouton Continuer et callback onSaved', (
    t,
  ) async {
    when(() => repo.create(any())).thenAnswer((_) async => addr('n'));
    await pump(t, forCheckout: true, withCallback: true);
    expect(find.text('Adresse de livraison'), findsOneWidget);
    expect(find.text('Enregistrer'), findsNothing);
    await fillValid(t);
    await submit(t, label: 'Continuer');
    expect(saved?.id, 'n');
    expect(find.text('Adresse enregistrée.'), findsNothing);
  });

  testWidgets('erreur 400 : messages affichés sous les champs', (t) async {
    when(() => repo.create(any())).thenAnswer(
      (_) async => throw const ValidationFailure(
        'Invalide',
        fieldErrors: {
          'phone': ['Numéro algérien invalide côté serveur'],
          'commune': ['Cette commune n\'appartient pas à la wilaya choisie.'],
          'street': ['Rue refusée'],
        },
      ),
    );
    await pump(t);
    await fillValid(t);
    await submit(t);
    expect(find.text('Numéro algérien invalide côté serveur'), findsOneWidget);
    expect(find.textContaining('n\'appartient pas'), findsOneWidget);
    expect(find.text('Rue refusée'), findsOneWidget);
    expect(find.text('OUVRIR'), findsNothing); // on reste sur le formulaire
  });

  testWidgets('erreur métier (422) : alerte en haut du formulaire', (t) async {
    when(() => repo.create(any())).thenAnswer(
      (_) async => throw const BusinessFailure(
        'Limite de 20 adresses atteinte.',
        code: 'ADDRESS_LIMIT_REACHED',
      ),
    );
    await pump(t);
    await fillValid(t);
    await submit(t);
    expect(find.text('Limite de 20 adresses atteinte.'), findsOneWidget);
  });

  testWidgets('bouton en chargement pendant l\'envoi', (t) async {
    final completer = Completer<Address>();
    when(() => repo.create(any())).thenAnswer((_) => completer.future);
    await pump(t);
    await fillValid(t);
    await t.tap(find.widgetWithText(AppButton, 'Enregistrer'));
    await t.pump();
    final button = t.widget<AppButton>(find.byType(AppButton));
    expect(button.isLoading, isTrue);
    completer.complete(addr('n'));
    await t.pumpAndSettle();
  });

  group('modification', () {
    testWidgets('préremplit les champs', (t) async {
      await pump(t, addressId: 'e1');
      expect(find.text('Modifier l’adresse'), findsOneWidget);
      expect(
        t.widget<TextFormField>(field('Prénom')).controller!.text,
        'Amine',
      );
      expect(
        t.widget<TextFormField>(field('Téléphone')).controller!.text,
        '550123456',
      );
      expect(
        t.widget<TextFormField>(field('Wilaya')).controller!.text,
        '16 - Alger',
      );
      expect(
        t.widget<TextFormField>(field('Commune')).controller!.text,
        'Bab Ezzouar',
      );
      expect(
        t.widget<TextFormField>(field('Code postal')).controller!.text,
        '16000',
      );
    });

    testWidgets('enregistre via update', (t) async {
      when(() => repo.update('e1', any())).thenAnswer((_) async => addr('e1'));
      await pump(t, addressId: 'e1');
      await type(t, 'Rue', 'Nouvelle rue');
      await submit(t);
      final draft =
          verify(() => repo.update('e1', captureAny())).captured.single
              as AddressDraft;
      expect(draft.street, 'Nouvelle rue');
      expect(draft.phone, '+213550123456');
      expect(find.text('Adresse mise à jour.'), findsOneWidget);
    });

    testWidgets('adresse introuvable : message', (t) async {
      await pump(t, addressId: 'inconnue');
      expect(find.text('Cette adresse n’existe plus.'), findsOneWidget);
    });

    testWidgets('wilaya devenue exclue : erreur et bouton désactivé', (
      t,
    ) async {
      when(() => repo.addresses()).thenAnswer(
        (_) async => [addr('e1', wilaya: adrar, isDeliverable: false)],
      );
      await pump(t, addressId: 'e1');
      expect(find.textContaining('n’est plus livrée'), findsOneWidget);
      final button = t.widget<AppButton>(find.byType(AppButton));
      expect(button.onPressed, isNull);
    });

    testWidgets('erreur de chargement : réessayer', (t) async {
      when(
        () => repo.addresses(),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await pump(t, addressId: 'e1');
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });
}
