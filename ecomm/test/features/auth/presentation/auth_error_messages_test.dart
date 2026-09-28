import 'package:ecomm/core/errors/failure.dart';
import 'package:ecomm/features/auth/presentation/auth_error_messages.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('authFormMessage', () {
    test('null si pas d\'erreur', () {
      expect(authFormMessage(null), isNull);
    });

    test('INVALID_CREDENTIALS -> message dedie', () {
      const failure = UnauthorizedFailure('x', 'INVALID_CREDENTIALS');
      expect(authFormMessage(failure), 'Email ou mot de passe incorrect.');
    });

    test('EMAIL_TAKEN -> null (affiche sur le champ email)', () {
      const failure = ConflictFailure('deja pris', code: 'EMAIL_TAKEN');
      expect(authFormMessage(failure), isNull);
    });

    test('PHONE_TAKEN -> null (affiche sur le champ phone)', () {
      const failure = ConflictFailure('deja pris', code: 'PHONE_TAKEN');
      expect(authFormMessage(failure), isNull);
    });

    test('ValidationFailure avec fieldErrors -> null (affiche par champ)', () {
      const failure = ValidationFailure(
        'invalide',
        fieldErrors: {
          'email': ['obligatoire'],
        },
      );
      expect(authFormMessage(failure), isNull);
    });

    test('erreur generique -> message brut', () {
      const failure = NetworkFailure('Pas de reseau');
      expect(authFormMessage(failure), 'Pas de reseau');
    });
  });

  group('authFieldError', () {
    test('ValidationFailure : renvoie le message du champ demande', () {
      const failure = ValidationFailure(
        'invalide',
        fieldErrors: {
          'phone': ['Numero invalide'],
        },
      );
      expect(authFieldError(failure, 'phone'), 'Numero invalide');
      expect(authFieldError(failure, 'email'), isNull);
    });

    test('EMAIL_TAKEN -> message sur le champ email uniquement', () {
      const failure = ConflictFailure(
        'Email deja utilise',
        code: 'EMAIL_TAKEN',
      );
      expect(authFieldError(failure, 'email'), 'Email deja utilise');
      expect(authFieldError(failure, 'phone'), isNull);
    });

    test('PHONE_TAKEN -> message sur le champ phone uniquement', () {
      const failure = ConflictFailure(
        'Telephone deja utilise',
        code: 'PHONE_TAKEN',
      );
      expect(authFieldError(failure, 'phone'), 'Telephone deja utilise');
      expect(authFieldError(failure, 'email'), isNull);
    });

    test('pas d\'erreur -> null', () {
      expect(authFieldError(null, 'email'), isNull);
    });
  });
}
