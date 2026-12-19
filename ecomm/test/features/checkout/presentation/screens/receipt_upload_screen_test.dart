import 'dart:typed_data';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/checkout/domain/checkout_entities.dart';
import 'package:ecomm/features/checkout/presentation/screens/receipt_upload_screen.dart';
import 'package:ecomm/shared/widgets/app_button.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../checkout_fixtures.dart';
import '../../checkout_pump.dart';

class FakePicker implements ReceiptPicker {
  FakePicker({this.photo, this.image, this.pdf, this.fail = false});

  PickedReceipt? photo;
  PickedReceipt? image;
  PickedReceipt? pdf;
  bool fail;

  Future<PickedReceipt?> _r(PickedReceipt? r) async {
    if (fail) throw Exception('camera');
    return r;
  }

  @override
  Future<PickedReceipt?> takePhoto() => _r(photo);

  @override
  Future<PickedReceipt?> pickImage() => _r(image);

  @override
  Future<PickedReceipt?> pickPdf() => _r(pdf);
}

// PNG 1x1 valide (l'aperçu décode l'image).
final png = Uint8List.fromList(const [
  0x89,
  0x50,
  0x4E,
  0x47,
  0x0D,
  0x0A,
  0x1A,
  0x0A,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x48,
  0x44,
  0x52,
  0x00,
  0x00,
  0x00,
  0x01,
  0x00,
  0x00,
  0x00,
  0x01,
  0x08,
  0x06,
  0x00,
  0x00,
  0x00,
  0x1F,
  0x15,
  0xC4,
  0x89,
  0x00,
  0x00,
  0x00,
  0x0D,
  0x49,
  0x44,
  0x41,
  0x54,
  0x78,
  0x9C,
  0x63,
  0xF8,
  0xFF,
  0xFF,
  0x3F,
  0x00,
  0x05,
  0xFE,
  0x02,
  0xFE,
  0xA7,
  0x35,
  0x81,
  0x84,
  0x00,
  0x00,
  0x00,
  0x00,
  0x49,
  0x45,
  0x4E,
  0x44,
  0xAE,
  0x42,
  0x60,
  0x82,
]);

void main() {
  late MockCheckoutRepository repo;

  setUp(() => repo = MockCheckoutRepository());

  PlacedOrder bankOrder({
    bool canSubmit = true,
    OrderReceipt? receipt,
    BankDetails? bank = bankDetails,
  }) => placedOrder(
    method: PaymentMethod.bankTransfer,
    canSubmitReceipt: canSubmit,
    receipt: receipt,
    bank: bank,
  );

  Future<void> pump(
    WidgetTester tester,
    PlacedOrder order,
    FakePicker picker,
  ) async {
    when(() => repo.order('o1')).thenAnswer((_) async => order);
    await pumpCheckout(
      tester,
      const ReceiptUploadScreen(orderId: 'o1'),
      repo: repo,
      scaffold: false,
      overrides: [receiptPickerProvider.overrideWithValue(picker)],
    );
    await tester.pumpAndSettle();
  }

  AppButton sendButton(WidgetTester tester) => tester.widget<AppButton>(
    find.widgetWithText(AppButton, 'Envoyer le reçu'),
  );

  testWidgets('rendu : numéro, coordonnées, sources, envoi désactivé', (
    tester,
  ) async {
    await pump(tester, bankOrder(), FakePicker());
    expect(find.text('Reçu de paiement'), findsOneWidget);
    expect(find.text('Commande CMD-2026-000001'), findsOneWidget);
    expect(find.text('Informations de virement'), findsOneWidget);
    expect(find.text('Photo'), findsOneWidget);
    expect(find.text('Galerie'), findsOneWidget);
    expect(find.text('PDF'), findsOneWidget);
    expect(find.textContaining('5 Mo max'), findsOneWidget);
    expect(sendButton(tester).onPressed, isNull);
  });

  testWidgets('PDF choisi : nom affiché, envoi actif, submitReceipt appelé', (
    tester,
  ) async {
    when(
      () => repo.submitReceipt(
        'o1',
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    ).thenAnswer((_) async => bankOrder(canSubmit: false));
    final bytes = Uint8List.fromList(List.filled(100, 1));
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        pdf: PickedReceipt(name: 'recu.pdf', bytes: bytes),
      ),
    );
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    expect(find.text('recu.pdf'), findsOneWidget);
    expect(sendButton(tester).onPressed, isNotNull);
    await tester.tap(find.text('Envoyer le reçu'));
    await tester.pumpAndSettle();
    verify(
      () => repo.submitReceipt('o1', bytes: bytes, filename: 'recu.pdf'),
    ).called(1);
    expect(
      find.text('Reçu envoyé. Nous vous tiendrons informé.'),
      findsOneWidget,
    );
    // Fichier vidé après l'envoi.
    expect(find.text('recu.pdf'), findsNothing);
  });

  testWidgets('photo de la caméra : aperçu image, puis retrait', (
    tester,
  ) async {
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        photo: PickedReceipt(name: 'photo.jpg', bytes: png),
      ),
    );
    await tester.tap(find.text('Photo'));
    await tester.pumpAndSettle();
    expect(find.bySemanticsLabel('Aperçu du reçu'), findsOneWidget);
    expect(sendButton(tester).onPressed, isNotNull);
    await tester.tap(find.byTooltip('Retirer le fichier'));
    await tester.pumpAndSettle();
    expect(sendButton(tester).onPressed, isNull);
    expect(
      find.text('Ajoutez la photo ou le PDF de votre reçu'),
      findsOneWidget,
    );
  });

  testWidgets('galerie : image acceptée', (tester) async {
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        image: PickedReceipt(name: 'g.png', bytes: png),
      ),
    );
    await tester.tap(find.text('Galerie'));
    await tester.pumpAndSettle();
    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('fichier > 5 Mo refusé', (tester) async {
    final big = Uint8List(receiptMaxBytes + 1);
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        pdf: PickedReceipt(name: 'gros.pdf', bytes: big),
      ),
    );
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Le fichier dépasse 5 Mo.'), findsOneWidget);
    expect(find.text('gros.pdf'), findsNothing);
    expect(sendButton(tester).onPressed, isNull);
    verifyNever(
      () => repo.submitReceipt(
        any(),
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    );
  });

  testWidgets('fichier de 5 Mo pile accepté', (tester) async {
    final exact = Uint8List(receiptMaxBytes);
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        pdf: PickedReceipt(name: 'ok.pdf', bytes: exact),
      ),
    );
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Le fichier dépasse 5 Mo.'), findsNothing);
    expect(sendButton(tester).onPressed, isNotNull);
  });

  testWidgets('sélection annulée : rien ne change', (tester) async {
    await pump(tester, bankOrder(), FakePicker());
    await tester.tap(find.text('Galerie'));
    await tester.pumpAndSettle();
    expect(sendButton(tester).onPressed, isNull);
    expect(find.byType(AppButton), findsWidgets);
  });

  testWidgets('accès appareil impossible : message d\'erreur', (tester) async {
    await pump(tester, bankOrder(), FakePicker(fail: true));
    await tester.tap(find.text('Photo'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Impossible d’accéder'), findsOneWidget);
  });

  testWidgets('erreur API à l\'envoi : message affiché, fichier conservé', (
    tester,
  ) async {
    when(
      () => repo.submitReceipt(
        any(),
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    ).thenAnswer(
      (_) async => throw const ConflictFailure(
        'Un reçu est déjà en cours de validation.',
        code: 'RECEIPT_ALREADY_SUBMITTED',
      ),
    );
    await pump(
      tester,
      bankOrder(),
      FakePicker(
        pdf: PickedReceipt(name: 'r.pdf', bytes: Uint8List(10)),
      ),
    );
    await tester.tap(find.text('PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Envoyer le reçu'));
    await tester.pumpAndSettle();
    expect(
      find.text('Un reçu est déjà en cours de validation.'),
      findsOneWidget,
    );
    expect(find.text('r.pdf'), findsOneWidget);
    expect(sendButton(tester).isLoading, isFalse);
  });

  testWidgets('reçu rejeté : bannière avec motif et envoi possible', (
    tester,
  ) async {
    await pump(
      tester,
      bankOrder(
        receipt: const OrderReceipt(
          status: ReceiptStatus.rejected,
          rejectionReason: 'Illisible',
        ),
      ),
      FakePicker(),
    );
    expect(find.text('Reçu refusé'), findsOneWidget);
    expect(find.textContaining('Illisible'), findsOneWidget);
    expect(find.text('Envoyer le reçu'), findsOneWidget);
  });

  testWidgets('reçu en attente : pas d\'envoi', (tester) async {
    await pump(
      tester,
      bankOrder(
        canSubmit: false,
        receipt: const OrderReceipt(status: ReceiptStatus.pending),
      ),
      FakePicker(),
    );
    expect(find.text('Reçu en attente de validation'), findsOneWidget);
    expect(find.text('Envoyer le reçu'), findsNothing);
    expect(find.text('Galerie'), findsNothing);
  });

  testWidgets('commande sans reçu attendu (COD) : avertissement', (
    tester,
  ) async {
    await pump(tester, placedOrder(canSubmitReceipt: false), FakePicker());
    expect(find.textContaining('n’attend pas de reçu'), findsOneWidget);
    expect(find.text('Envoyer le reçu'), findsNothing);
  });

  testWidgets('erreur de chargement', (tester) async {
    when(
      () => repo.order('o1'),
    ).thenAnswer((_) async => throw const NetworkFailure());
    await pumpCheckout(
      tester,
      const ReceiptUploadScreen(orderId: 'o1'),
      repo: repo,
      scaffold: false,
      overrides: [receiptPickerProvider.overrideWithValue(FakePicker())],
    );
    await tester.pumpAndSettle();
    expect(find.text('Réessayer'), findsOneWidget);
  });
}
