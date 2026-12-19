import 'dart:typed_data';

import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

import '../../profile_fixtures.dart';

void main() {
  late MockProfileRepository repository;
  late List<User> changed;
  var saved = 0;

  setUpAll(registerProfileFallbacks);

  setUp(() {
    repository = MockProfileRepository();
    changed = [];
    saved = 0;
  });

  Future<void> pump(
    WidgetTester tester, {
    User user = sara,
    AvatarPicker? picker,
  }) => pumpScreen(
    tester,
    EditProfileScreen(
      user: user,
      onUserChanged: changed.add,
      onSaved: () => saved++,
    ),
    repository: repository,
    overrides: [
      if (picker != null) avatarPickerProvider.overrideWithValue(picker),
    ],
  );

  Finder field(int i) => find.byType(TextFormField).at(i);

  testWidgets('préremplit prénom, nom, email (désactivé) et téléphone', (
    tester,
  ) async {
    await pump(tester);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('Ali'), findsOneWidget);
    expect(find.text('sara@example.com'), findsOneWidget);
    expect(find.text('0555123456'), findsOneWidget);
    final email = tester.widget<TextField>(
      find.descendant(of: field(2), matching: find.byType(TextField)),
    );
    expect(email.enabled, isFalse);
  });

  testWidgets('prénom vide : validation locale, aucun envoi', (tester) async {
    await pump(tester);
    await tester.enterText(field(0), '');
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Champ obligatoire'), findsOneWidget);
    verifyNever(() => repository.updateProfile(any()));
  });

  testWidgets('téléphone invalide : validation locale', (tester) async {
    await pump(tester);
    await tester.enterText(field(3), 'abc');
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Numéro de téléphone invalide'), findsOneWidget);
    verifyNever(() => repository.updateProfile(any()));
  });

  testWidgets('envoi : ProfileUpdate, onUserChanged puis onSaved', (
    tester,
  ) async {
    const updated = User(
      id: 'u-1',
      email: 'sara@example.com',
      firstName: 'Nora',
      lastName: 'Ali',
    );
    when(
      () => repository.updateProfile(any()),
    ).thenAnswer((_) async => updated);
    await pump(tester);

    await tester.enterText(field(0), 'Nora');
    await tapVisible(tester, find.text('Femme'));
    await tapVisible(tester, find.text('Enregistrer'));

    final update =
        verify(() => repository.updateProfile(captureAny())).captured.single
            as ProfileUpdate;
    expect(update.firstName, 'Nora');
    expect(update.lastName, 'Ali');
    expect(update.phone, '0555123456');
    expect(update.gender, Gender.female);
    expect(changed, [updated]);
    expect(saved, 1);
    expect(find.text('Profil mis à jour.'), findsOneWidget);
  });

  testWidgets('un second appui sur le genre le désélectionne', (tester) async {
    when(() => repository.updateProfile(any())).thenAnswer((_) async => sara);
    await pump(tester, user: sara.copyWith(gender: Gender.male));
    await tapVisible(tester, find.text('Homme'));
    await tapVisible(tester, find.text('Enregistrer'));
    final update =
        verify(() => repository.updateProfile(captureAny())).captured.single
            as ProfileUpdate;
    expect(update.gender, isNull);
  });

  testWidgets('PHONE_TAKEN affiché sur le champ téléphone, pas d\'alerte', (
    tester,
  ) async {
    when(
      () => repository.updateProfile(any()),
    ).thenAnswer((_) async => throw businessPhoneTaken);
    await pump(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text(businessPhoneTaken.message), findsOneWidget);
    expect(changed, isEmpty);
    expect(saved, 0);
  });

  testWidgets('erreur 400 : message sous le champ concerné', (tester) async {
    when(() => repository.updateProfile(any())).thenAnswer(
      (_) async => throw const ValidationFailure(
        'Invalide',
        fieldErrors: {
          'birth_date': ['Vous devez avoir au moins 13 ans.'],
        },
      ),
    );
    await pump(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text('Vous devez avoir au moins 13 ans.'), findsOneWidget);
    expect(find.text('Invalide'), findsNothing);
  });

  testWidgets('erreur réseau : alerte globale', (tester) async {
    when(
      () => repository.updateProfile(any()),
    ).thenAnswer((_) async => throw const NetworkFailure());
    await pump(tester);
    await tapVisible(tester, find.text('Enregistrer'));
    expect(find.text(const NetworkFailure().message), findsOneWidget);
    expect(saved, 0);
  });

  testWidgets('avatar : galerie -> upload et onUserChanged', (tester) async {
    const withAvatar = User(
      id: 'u-1',
      email: 'sara@example.com',
      avatarUrl: 'https://cdn.example.com/a.png',
    );
    final picker = FakeAvatarPicker(
      PickedAvatar(name: 'a.png', bytes: Uint8List.fromList([1, 2, 3])),
    );
    when(
      () => repository.uploadAvatar(
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    ).thenAnswer((_) async => withAvatar);
    await pump(tester, picker: picker);

    await tester.tap(find.byKey(const Key('avatar-change')));
    await tester.pumpAndSettle();
    expect(find.text('Retirer la photo'), findsNothing); // pas d'avatar
    await tester.tap(find.text('Choisir dans la galerie'));
    await tester.pumpAndSettle();

    expect(picker.lastCamera, isFalse);
    verify(
      () => repository.uploadAvatar(bytes: [1, 2, 3], filename: 'a.png'),
    ).called(1);
    expect(changed, [withAvatar]);
  });

  testWidgets('avatar : photo -> caméra ; annulation du picker sans appel', (
    tester,
  ) async {
    final picker = FakeAvatarPicker(null);
    await pump(tester, picker: picker);
    await tester.tap(find.byKey(const Key('avatar-change')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Prendre une photo'));
    await tester.pumpAndSettle();
    expect(picker.lastCamera, isTrue);
    verifyNever(
      () => repository.uploadAvatar(
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    );
    expect(changed, isEmpty);
  });

  testWidgets('avatar : retirer la photo', (tester) async {
    when(repository.removeAvatar).thenAnswer((_) async => sara);
    await pump(
      tester,
      user: sara.copyWith(avatarUrl: 'https://cdn.example.com/a.png'),
    );
    await tester.tap(find.byKey(const Key('avatar-change')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Retirer la photo'));
    await tester.pumpAndSettle();
    verify(repository.removeAvatar).called(1);
    expect(changed, [sara]);
  });

  testWidgets('avatar : échec -> snackbar avec l\'erreur du champ', (
    tester,
  ) async {
    when(
      () => repository.uploadAvatar(
        bytes: any(named: 'bytes'),
        filename: any(named: 'filename'),
      ),
    ).thenAnswer(
      (_) async => throw const ValidationFailure(
        'Invalide',
        fieldErrors: {
          'avatar': ['L\'image ne doit pas dépasser 2 Mo.'],
        },
      ),
    );
    await pump(
      tester,
      picker: FakeAvatarPicker(PickedAvatar(name: 'a.png', bytes: [1])),
    );
    await tester.tap(find.byKey(const Key('avatar-change')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choisir dans la galerie'));
    await tester.pumpAndSettle();
    expect(find.text('L\'image ne doit pas dépasser 2 Mo.'), findsOneWidget);
    expect(changed, isEmpty);
  });
}
