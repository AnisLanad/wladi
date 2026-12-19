import 'package:ecomm/features/auth/data/models/user_model.dart';
import 'package:ecomm/features/auth/domain/user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('UserModel.fromJson', () {
    test('lit les champs snake_case de UserSerializer', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'sara@example.com',
        'phone': '0555123456',
        'first_name': 'Sara',
        'last_name': 'Ali',
        'avatar_url': 'https://cdn.example.com/a.png',
        'is_verified': true,
        'role': 'customer',
      });

      expect(model.id, 'u-1');
      expect(model.email, 'sara@example.com');
      expect(model.phone, '0555123456');
      expect(model.firstName, 'Sara');
      expect(model.lastName, 'Ali');
      expect(model.avatarUrl, 'https://cdn.example.com/a.png');
      expect(model.isVerified, isTrue);
      expect(model.role, 'customer');
    });

    test('avatar_url vide devient null dans l\'entite', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'sara@example.com',
        'avatar_url': '',
        'role': 'customer',
      });

      expect(model.toEntity().avatarUrl, isNull);
    });

    test('phone absent -> null', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'sara@example.com',
        'role': 'customer',
      });

      expect(model.phone, isNull);
    });

    test('role admin -> UserRole.admin dans l\'entite', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'admin@example.com',
        'role': 'admin',
      });

      expect(model.toEntity().role, UserRole.admin);
    });

    test('role inconnu -> UserRole.customer par defaut', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'x@example.com',
        'role': 'autre',
      });

      expect(model.toEntity().role, UserRole.customer);
    });

    test('toEntity conserve id/email/isVerified', () {
      final model = UserModel.fromJson({
        'id': 'u-42',
        'email': 'user@example.com',
        'first_name': 'A',
        'last_name': 'B',
        'is_verified': true,
        'role': 'customer',
      });

      final entity = model.toEntity();
      expect(entity.id, 'u-42');
      expect(entity.isVerified, isTrue);
      expect(entity.fullName, 'A B');
    });
  });

  group('AuthSessionModel.fromJson', () {
    test('lit access, refresh et l\'utilisateur imbrique', () {
      final session = AuthSessionModel.fromJson({
        'access': 'access-token',
        'refresh': 'refresh-token',
        'user': {'id': 'u-1', 'email': 'sara@example.com', 'role': 'customer'},
      });

      expect(session.access, 'access-token');
      expect(session.refresh, 'refresh-token');
      expect(session.user.email, 'sara@example.com');
    });
  });

  group('UserModel.has_password', () {
    test('absent -> true', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'sara@example.com',
        'role': 'customer',
      });
      expect(model.hasPassword, isTrue);
      expect(model.toEntity().hasPassword, isTrue);
    });

    test('false propage a l\'entite', () {
      final model = UserModel.fromJson({
        'id': 'u-1',
        'email': 'sara@example.com',
        'role': 'customer',
        'has_password': false,
      });
      expect(model.hasPassword, isFalse);
      expect(model.toEntity().hasPassword, isFalse);
    });
  });
}
