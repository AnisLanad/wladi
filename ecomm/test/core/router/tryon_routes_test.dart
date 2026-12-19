import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('route /try-on (Module 15)', () {
    test('nom et chemin', () {
      expect(AppRoutes.tryOn, 'try-on');
      expect(AppRoutes.path(AppRoutes.tryOn), '/try-on');
    });

    test('protégée par la session', () {
      expect(AppRoutes.isProtected('/try-on'), isTrue);
    });

    test('invité -> /login avec from', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/try-on'),
        ),
        '/login?from=%2Ftry-on',
      );
    });

    test('connecté -> pas de redirection', () {
      expect(
        resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse('/try-on'),
        ),
        isNull,
      );
    });
  });
}
