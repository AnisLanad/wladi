import 'package:ecomm/core/utils/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Validators.required', () {
    test('renvoie une erreur si null ou vide', () {
      expect(Validators.required(null), isNotNull);
      expect(Validators.required(''), isNotNull);
      expect(Validators.required('   '), isNotNull);
    });

    test('renvoie null si une valeur est presente', () {
      expect(Validators.required('valeur'), isNull);
    });

    test('accepte un message personnalise', () {
      expect(Validators.required(null, message: 'Requis'), 'Requis');
    });
  });

  group('Validators.email', () {
    test('refuse une valeur vide', () {
      expect(Validators.email(null), isNotNull);
    });

    test('refuse un format invalide', () {
      expect(Validators.email('pas-un-email'), isNotNull);
    });

    test('accepte un email valide', () {
      expect(Validators.email('user@example.com'), isNull);
    });
  });

  group('Validators.minLength', () {
    test('refuse une valeur trop courte', () {
      expect(Validators.minLength('abc', 8), isNotNull);
    });

    test('refuse une valeur vide', () {
      expect(Validators.minLength(null, 8), isNotNull);
    });

    test('accepte une valeur suffisamment longue', () {
      expect(Validators.minLength('motdepasse123', 8), isNull);
    });
  });

  group('Validators.password', () {
    test('refuse un mot de passe trop court', () {
      expect(Validators.password('abc123'), isNotNull);
    });

    test('refuse un mot de passe compose uniquement de chiffres', () {
      expect(Validators.password('12345678'), isNotNull);
    });

    test('accepte un mot de passe valide', () {
      expect(Validators.password('motdepasse123'), isNull);
    });
  });

  group('Validators.confirmPassword', () {
    test('refuse une valeur vide', () {
      expect(Validators.confirmPassword(null, 'motdepasse123'), isNotNull);
    });

    test('refuse une confirmation differente', () {
      expect(
        Validators.confirmPassword('autrechose', 'motdepasse123'),
        isNotNull,
      );
    });

    test('accepte une confirmation identique', () {
      expect(
        Validators.confirmPassword('motdepasse123', 'motdepasse123'),
        isNull,
      );
    });
  });

  group('Validators.optionalPhone', () {
    test('accepte une valeur vide (facultatif)', () {
      expect(Validators.optionalPhone(null), isNull);
      expect(Validators.optionalPhone(''), isNull);
    });

    test('accepte un numero avec espaces/tirets', () {
      expect(Validators.optionalPhone('05 55 12 34 56'), isNull);
      expect(Validators.optionalPhone('+213-555-123-456'), isNull);
    });

    test('refuse un numero trop court ou avec des lettres', () {
      expect(Validators.optionalPhone('123'), isNotNull);
      expect(Validators.optionalPhone('abcdefgh'), isNotNull);
    });
  });

  group('Validators.otp', () {
    test('refuse un code incomplet ou non numerique', () {
      expect(Validators.otp('123'), isNotNull);
      expect(Validators.otp('12345a'), isNotNull);
      expect(Validators.otp(null), isNotNull);
    });

    test('accepte un code a 6 chiffres', () {
      expect(Validators.otp('123456'), isNull);
    });

    test('respecte une longueur personnalisee', () {
      expect(Validators.otp('1234', length: 4), isNull);
    });
  });

  group('Validators.phone (obligatoire)', () {
    test('refuse vide / espaces / null', () {
      expect(Validators.phone(null), isNotNull);
      expect(Validators.phone(''), isNotNull);
      expect(Validators.phone('   '), isNotNull);
    });

    test('refuse un numéro invalide', () {
      expect(Validators.phone('abc'), 'Numéro de téléphone invalide');
      expect(Validators.phone('1234567'), isNotNull); // 7 chiffres
      expect(Validators.phone('1234567890123456'), isNotNull); // 16 chiffres
    });

    test('accepte les formats usuels (bornes 8 et 15 chiffres)', () {
      expect(Validators.phone('0555123456'), isNull);
      expect(Validators.phone('05 55 12 34 56'), isNull);
      expect(Validators.phone('+213555123456'), isNull);
      expect(Validators.phone('12345678'), isNull);
      expect(Validators.phone('123456789012345'), isNull);
    });
  });
}
