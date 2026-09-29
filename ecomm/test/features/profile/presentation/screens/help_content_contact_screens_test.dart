import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/presentation/screens/contact_screen.dart';
import 'package:ecomm/features/profile/presentation/screens/content_page_screen.dart';
import 'package:ecomm/features/profile/presentation/screens/help_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;

  setUpAll(() async {
    registerProfileFallbacks();
    await initializeDateFormatting('fr');
  });
  setUp(() => repository = MockProfileRepository());

  group('HelpScreen', () {
    testWidgets('liste les pages publiées et ouvre celle touchée', (
      tester,
    ) async {
      when(repository.pages).thenAnswer(
        (_) async => const [
          ContentPage(slug: 'faq', title: 'Questions fréquentes'),
          ContentPage(slug: 'terms', title: 'Conditions générales'),
        ],
      );
      String? opened;
      await pumpScreen(
        tester,
        HelpScreen(onOpenPage: (s) => opened = s),
        repository: repository,
      );
      expect(find.text('Questions fréquentes'), findsOneWidget);
      expect(find.text('Conditions générales'), findsOneWidget);
      await tester.tap(find.byKey(const Key('help-page-terms')));
      expect(opened, 'terms');
    });

    testWidgets('Nous contacter appelle onContact', (tester) async {
      when(repository.pages).thenAnswer((_) async => const []);
      var contact = 0;
      await pumpScreen(
        tester,
        HelpScreen(onOpenPage: (_) {}, onContact: () => contact++),
        repository: repository,
      );
      expect(find.text('Informations'), findsNothing);
      await tester.tap(find.byKey(const Key('help-contact')));
      expect(contact, 1);
    });

    testWidgets('erreur : état d\'erreur puis Réessayer', (tester) async {
      when(
        repository.pages,
      ).thenAnswer((_) async => throw const NetworkFailure());
      await pumpScreen(
        tester,
        HelpScreen(onOpenPage: (_) {}),
        repository: repository,
      );
      expect(find.text('Vous êtes hors ligne'), findsOneWidget);

      when(repository.pages).thenAnswer(
        (_) async => const [ContentPage(slug: 'faq', title: 'FAQ')],
      );
      await tester.tap(find.text('Réessayer'));
      await tester.pumpAndSettle();
      expect(find.text('FAQ'), findsOneWidget);
    });

    testWidgets('chargement : loader', (tester) async {
      when(repository.pages).thenAnswer(
        (_) => Future.delayed(
          const Duration(seconds: 1),
          () => <ContentPage>[],
        ),
      );
      await tester.pumpWidget(
        wrap(HelpScreen(onOpenPage: (_) {}), repository),
      );
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsWidgets);
      await tester.pump(const Duration(seconds: 2));
    });
  });

  group('ContentPageScreen', () {
    testWidgets('affiche titre, date de mise à jour et corps', (tester) async {
      when(() => repository.page('terms')).thenAnswer(
        (_) async => ContentPage(
          slug: 'terms',
          title: 'Conditions générales',
          body: '  Article 1\n\nArticle 2  ',
          updatedAt: DateTime(2026, 3, 4),
        ),
      );
      await pumpScreen(
        tester,
        const ContentPageScreen(slug: 'terms'),
        repository: repository,
      );
      expect(find.text('Conditions générales'), findsNWidgets(2)); // appbar + titre
      expect(find.textContaining('Mis à jour le'), findsOneWidget);
      expect(find.textContaining('Article 1'), findsOneWidget);
    });

    testWidgets('page introuvable : état d\'erreur', (tester) async {
      when(() => repository.page('nope')).thenAnswer(
        (_) async => throw const NotFoundFailure('Page introuvable.'),
      );
      await pumpScreen(
        tester,
        const ContentPageScreen(slug: 'nope'),
        repository: repository,
      );
      expect(find.text('Page introuvable.'), findsOneWidget);
      expect(find.text('Réessayer'), findsOneWidget);
    });
  });

  group('ContactScreen', () {
    Finder message() => find.descendant(
      of: find.byKey(const Key('contact-message')),
      matching: find.byType(TextFormField),
    );

    testWidgets('affiche l\'email de réponse et préremplit le téléphone', (
      tester,
    ) async {
      await pumpScreen(
        tester,
        const ContactScreen(
          email: 'sara@example.com',
          initialPhone: '0555123456',
        ),
        repository: repository,
      );
      expect(find.textContaining('sara@example.com'), findsOneWidget);
      expect(find.text('0555123456'), findsOneWidget);
    });

    testWidgets('message vide ou < 10 caractères refusé', (tester) async {
      await pumpScreen(tester, const ContactScreen(), repository: repository);
      await tapVisible(tester, find.text('Envoyer'));
      expect(find.text('Champ obligatoire'), findsOneWidget);

      await tester.enterText(message(), 'court');
      await tapVisible(tester, find.text('Envoyer'));
      expect(find.text('Au moins 10 caractères'), findsOneWidget);
      verifyNever(() => repository.contact(any()));
    });

    testWidgets('envoi : ContactRequest complet puis onSent', (tester) async {
      when(() => repository.contact(any())).thenAnswer((_) async {});
      var sent = 0;
      await pumpScreen(
        tester,
        ContactScreen(initialPhone: '0555123456', onSent: () => sent++),
        repository: repository,
      );
      await tapVisible(tester, find.text('Livraison'));
      await tester.enterText(
        find.widgetWithText(TextFormField, 'CMD-2026-000123 (facultatif)'),
        'LJ-42',
      );
      await tester.enterText(message(), 'Ma commande est en retard');
      await tapVisible(tester, find.text('Envoyer'));

      final request =
          verify(() => repository.contact(captureAny())).captured.single
              as ContactRequest;
      expect(request.subject, SupportSubject.delivery);
      expect(request.message, 'Ma commande est en retard');
      expect(request.orderNumber, 'LJ-42');
      expect(request.phone, '0555123456');
      expect(sent, 1);
    });

    testWidgets('erreur serveur sur le message affichée sous le champ', (
      tester,
    ) async {
      when(() => repository.contact(any())).thenAnswer(
        (_) async => throw const ValidationFailure(
          'Invalide',
          fieldErrors: {
            'message': ['Trop long.'],
          },
        ),
      );
      var sent = 0;
      await pumpScreen(
        tester,
        ContactScreen(onSent: () => sent++),
        repository: repository,
      );
      await tester.enterText(message(), 'Un message suffisamment long');
      await tapVisible(tester, find.text('Envoyer'));
      expect(find.text('Trop long.'), findsOneWidget);
      expect(sent, 0);
    });

    testWidgets('erreur réseau : alerte globale', (tester) async {
      when(
        () => repository.contact(any()),
      ).thenAnswer((_) async => throw const NetworkFailure());
      await pumpScreen(tester, const ContactScreen(), repository: repository);
      await tester.enterText(message(), 'Un message suffisamment long');
      await tapVisible(tester, find.text('Envoyer'));
      expect(find.text(const NetworkFailure().message), findsOneWidget);
    });
  });
}
