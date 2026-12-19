import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('routes du parcours Wladi (Module 14)', () {
    test('chemins', () {
      expect(AppRoutes.path(AppRoutes.setupChildren), '/setup/children');
      expect(AppRoutes.path(AppRoutes.setupInterests), '/setup/interests');
      expect(
        AppRoutes.path(AppRoutes.setupNotifications),
        '/setup/notifications',
      );
      expect(AppRoutes.path(AppRoutes.setupAddress), '/setup/address');
      expect(AppRoutes.path(AppRoutes.setupDone), '/setup/done');
      expect(AppRoutes.path(AppRoutes.myChildren), '/profile/children');
      expect(AppRoutes.path(AppRoutes.myInterests), '/profile/interests');
    });

    test('toutes les routes /setup/* sont protégées', () {
      for (final p in [
        '/setup',
        '/setup/children',
        '/setup/interests',
        '/setup/notifications',
        '/setup/address',
        '/setup/done',
      ]) {
        expect(AppRoutes.isProtected(p), isTrue, reason: p);
      }
    });

    test('setupStart : sans from / avec from encodé', () {
      expect(AppRoutes.setupStart(null), '/setup/children');
      expect(AppRoutes.setupStart(''), '/setup/children');
      expect(
        AppRoutes.setupStart('/cart?x=1'),
        '/setup/children?from=${Uri.encodeComponent('/cart?x=1')}',
      );
    });

    test('invité sur /setup/children -> /login avec from', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/setup/children'),
        ),
        '/login?from=%2Fsetup%2Fchildren',
      );
    });

    test('connecté sur /setup/* -> pas de redirection (from conservé)', () {
      for (final p in [
        '/setup/children?from=%2Fcart',
        '/setup/interests',
        '/setup/notifications',
        '/setup/address',
        '/setup/done',
      ]) {
        expect(
          resolveRedirect(status: AuthStatus.authenticated, uri: Uri.parse(p)),
          isNull,
          reason: p,
        );
      }
    });

    test('les écrans du profil exigent une session', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/profile/children'),
        ),
        isNotNull,
      );
      expect(
        resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse('/profile/interests'),
        ),
        isNull,
      );
    });

    test('vérification email réussie : un compte connecté sur /verify-email '
        'est renvoyé vers `from` (étape enfants)', () {
      final from = AppRoutes.setupStart('/cart');
      expect(
        resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse(
            '${AppRoutes.path(AppRoutes.verifyEmail)}?from=${Uri.encodeComponent(from)}',
          ),
        ),
        from,
      );
    });
  });
}
