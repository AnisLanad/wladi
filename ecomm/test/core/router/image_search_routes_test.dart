import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('route /image-search (Module 16)', () {
    test('nom et chemin', () {
      expect(AppRoutes.imageSearch, 'image-search');
      expect(AppRoutes.path(AppRoutes.imageSearch), '/image-search');
    });

    test('protégée par la session', () {
      expect(AppRoutes.isProtected('/image-search'), isTrue);
    });

    test('invité -> /login avec from', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/image-search'),
        ),
        '/login?from=%2Fimage-search',
      );
    });

    test('connecté -> pas de redirection', () {
      expect(
        resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse('/image-search'),
        ),
        isNull,
      );
    });
  });
}
