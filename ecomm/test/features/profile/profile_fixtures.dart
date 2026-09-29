import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:ecomm/features/profile/data/profile_repository_impl.dart';
import 'package:ecomm/features/profile/domain/profile_entities.dart';
import 'package:ecomm/features/profile/domain/profile_repository.dart';
import 'package:ecomm/features/profile/presentation/screens/edit_profile_screen.dart';
import 'package:ecomm/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockProfileRepository extends Mock implements ProfileRepository {}

class FakeAvatarPicker implements AvatarPicker {
  FakeAvatarPicker(this.result);

  final PickedAvatar? result;
  bool? lastCamera;

  @override
  Future<PickedAvatar?> pick({required bool camera}) async {
    lastCamera = camera;
    return result;
  }
}

const sara = User(
  id: 'u-1',
  email: 'sara@example.com',
  phone: '0555123456',
  firstName: 'Sara',
  lastName: 'Ali',
);

const businessPhoneTaken = ConflictFailure(
  'Un compte existe déjà avec ce numéro de téléphone.',
  code: 'PHONE_TAKEN',
);

const invalidPassword = BusinessFailure(
  'Le mot de passe actuel est incorrect.',
  code: 'INVALID_PASSWORD',
);

const activeOrders = BusinessFailure(
  'Vous avez une commande en cours.',
  code: 'ACTIVE_ORDERS',
);

void registerProfileFallbacks() {
  registerFallbackValue(const ProfileUpdate(firstName: 'a', lastName: 'b'));
  registerFallbackValue(const UserPreferences());
  registerFallbackValue(
    const ContactRequest(subject: SupportSubject.order, message: 'x'),
  );
}

/// Monte un écran plein page dans un `MaterialApp` avec le dépôt mocké.
Future<void> pumpScreen(
  WidgetTester tester,
  Widget screen, {
  required ProfileRepository repository,
  List<Override> overrides = const [],
}) async {
  // Écran haut : les ListView paresseuses construisent tout le formulaire.
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repository),
        ...overrides,
      ],
      child: MaterialApp(theme: AppTheme.light, home: screen),
    ),
  );
  await tester.pumpAndSettle();
}

/// Défile jusqu'au finder puis le touche.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Arbre de widgets sans pump (test d'états transitoires).
Widget wrap(Widget screen, ProfileRepository repository) => ProviderScope(
  overrides: [profileRepositoryProvider.overrideWithValue(repository)],
  child: MaterialApp(theme: AppTheme.light, home: screen),
);
