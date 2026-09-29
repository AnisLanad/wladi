import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('resolveRedirect', () {
    test('statut unknown -> vers /splash avec `from`', () {
      final redirect = resolveRedirect(
        status: AuthStatus.unknown,
        uri: Uri.parse('/profile'),
      );

      expect(redirect, '/splash?from=%2Fprofile');
    });

    test('statut unknown deja sur /splash -> pas de redirection', () {
      final redirect = resolveRedirect(
        status: AuthStatus.unknown,
        uri: Uri.parse('/splash'),
      );

      expect(redirect, isNull);
    });

    test('splash + statut connu avec `from` -> rejoint `from`', () {
      final redirect = resolveRedirect(
        status: AuthStatus.authenticated,
        uri: Uri.parse('/splash?from=%2Fcart'),
      );

      expect(redirect, '/cart');
    });

    test('splash + statut connu sans `from` -> accueil', () {
      final redirect = resolveRedirect(
        status: AuthStatus.authenticated,
        uri: Uri.parse('/splash'),
      );

      expect(redirect, AppRoutes.path(AppRoutes.home));
    });

    test('invite sur /profile -> /login avec `from`', () {
      final redirect = resolveRedirect(
        status: AuthStatus.unauthenticated,
        uri: Uri.parse('/profile'),
      );

      expect(redirect, '/login?from=%2Fprofile');
    });

    test(
      'invite sur /splash?from=/profile -> accueil (route protegee inaccessible)',
      () {
        final redirect = resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/splash?from=%2Fprofile'),
        );

        expect(redirect, AppRoutes.path(AppRoutes.home));
      },
    );

    test('connecte sur /login?from=/cart -> rejoint /cart', () {
      final redirect = resolveRedirect(
        status: AuthStatus.authenticated,
        uri: Uri.parse('/login?from=%2Fcart'),
      );

      expect(redirect, '/cart');
    });

    test('connecte sur /login sans `from` -> accueil', () {
      final redirect = resolveRedirect(
        status: AuthStatus.authenticated,
        uri: Uri.parse('/login'),
      );

      expect(redirect, AppRoutes.path(AppRoutes.home));
    });

    for (final publicPath in ['/', '/cart', '/search']) {
      test('route publique $publicPath -> aucune redirection (invite)', () {
        final redirect = resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse(publicPath),
        );

        expect(redirect, isNull);
      });

      test('route publique $publicPath -> aucune redirection (connecte)', () {
        final redirect = resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse(publicPath),
        );

        expect(redirect, isNull);
      });
    }
  });

  group('resolveRedirect - utilisateurs connectes hors des ecrans auth', () {
    for (final path in [
      '/register',
      '/verify-email',
      '/forgot-password',
      '/forgot-password/code',
    ]) {
      test('connecte sur $path sans `from` -> accueil', () {
        final redirect = resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse(path),
        );

        expect(redirect, AppRoutes.path(AppRoutes.home));
      });

      test('connecte sur $path?from=/cart -> rejoint /cart', () {
        final redirect = resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse('$path?from=%2Fcart'),
        );

        expect(redirect, '/cart');
      });
    }

    test('invite sur /register -> aucune redirection', () {
      final redirect = resolveRedirect(
        status: AuthStatus.unauthenticated,
        uri: Uri.parse('/register'),
      );

      expect(redirect, isNull);
    });
  });

  group('AppRoutes.isAuthRoute', () {
    test(
      'login, register, verify-email et forgot-password sont des routes auth',
      () {
        expect(AppRoutes.isAuthRoute('/login'), isTrue);
        expect(AppRoutes.isAuthRoute('/register'), isTrue);
        expect(AppRoutes.isAuthRoute('/verify-email'), isTrue);
        expect(AppRoutes.isAuthRoute('/forgot-password'), isTrue);
      },
    );

    test('les sous-routes de /forgot-password sont des routes auth', () {
      expect(AppRoutes.isAuthRoute('/forgot-password/code'), isTrue);
      expect(AppRoutes.isAuthRoute('/forgot-password/new-password'), isTrue);
      expect(AppRoutes.isAuthRoute('/forgot-password/success'), isTrue);
    });

    test('/, /cart, /profile ne sont pas des routes auth', () {
      expect(AppRoutes.isAuthRoute('/'), isFalse);
      expect(AppRoutes.isAuthRoute('/cart'), isFalse);
      expect(AppRoutes.isAuthRoute('/profile'), isFalse);
    });
  });

  group('AppRoutes.query', () {
    test('retire les valeurs nulles et vides', () {
      final query = AppRoutes.query({
        'email': 'sara@example.com',
        'from': null,
        'code': '',
      });

      expect(query, {'email': 'sara@example.com'});
    });

    test('renvoie une map vide si tous les parametres sont absents', () {
      expect(AppRoutes.query({'a': null, 'b': ''}), isEmpty);
    });
  });

  group('AppRoutes.isProtected', () {
    test('/profile est protege', () {
      expect(AppRoutes.isProtected('/profile'), isTrue);
    });

    test('/profile/edit (sous-route) est protege', () {
      expect(AppRoutes.isProtected('/profile/edit'), isTrue);
    });

    test('/, /cart et /search restent accessibles en invite', () {
      expect(AppRoutes.isProtected('/'), isFalse);
      expect(AppRoutes.isProtected('/cart'), isFalse);
      expect(AppRoutes.isProtected('/search'), isFalse);
    });
  });

  group('resolveRedirect - onboarding (Module 9)', () {
    test('onboarding non vu : toute route mene a /onboarding?from=', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/cart'),
          onboardingDone: false,
        ),
        '/onboarding?from=${Uri.encodeComponent('/cart')}',
      );
    });

    test('onboarding non vu depuis l\'accueil : /onboarding sans from', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/'),
          onboardingDone: false,
        ),
        '/onboarding',
      );
    });

    test('depuis le splash, la destination `from` est conservee', () {
      expect(
        resolveRedirect(
          status: AuthStatus.authenticated,
          uri: Uri.parse('/splash?from=%2Fcart'),
          onboardingDone: false,
        ),
        '/onboarding?from=%2Fcart',
      );
    });

    test('depuis le splash sans from : /onboarding', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/splash'),
          onboardingDone: false,
        ),
        '/onboarding',
      );
    });

    test('deja sur /onboarding : pas de redirection', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/onboarding?from=%2Fcart'),
          onboardingDone: false,
        ),
        isNull,
      );
    });

    test('statut unknown prime : passe par le splash', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unknown,
          uri: Uri.parse('/cart'),
          onboardingDone: false,
        ),
        '/splash?from=%2Fcart',
      );
    });

    test('onboarding fait : /onboarding renvoie vers `from` ou /', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/onboarding?from=%2Fcart'),
        ),
        '/cart',
      );
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/onboarding'),
        ),
        AppRoutes.path(AppRoutes.home),
      );
    });

    test('onboarding fait : comportement inchange', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/profile/settings'),
        ),
        '/login?from=%2Fprofile%2Fsettings',
      );
    });
  });

  group('routes du Module 9', () {
    test('chemins', () {
      expect(AppRoutes.path(AppRoutes.editProfile), '/profile/edit');
      expect(AppRoutes.path(AppRoutes.changePassword), '/profile/password');
      expect(AppRoutes.path(AppRoutes.settings), '/profile/settings');
      expect(AppRoutes.path(AppRoutes.contact), '/contact');
      expect(AppRoutes.path(AppRoutes.help), '/help');
      expect(AppRoutes.path(AppRoutes.contentPage), '/pages/:slug');
      expect(AppRoutes.path(AppRoutes.onboarding), '/onboarding');
    });

    test('profil, parametres et contact sont proteges ; aide et pages non', () {
      expect(AppRoutes.isProtected('/profile/edit'), isTrue);
      expect(AppRoutes.isProtected('/profile/password'), isTrue);
      expect(AppRoutes.isProtected('/profile/settings'), isTrue);
      expect(AppRoutes.isProtected('/contact'), isTrue);
      expect(AppRoutes.isProtected('/help'), isFalse);
      expect(AppRoutes.isProtected('/pages/faq'), isFalse);
    });

    test('invite sur /contact -> /login?from=', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/contact'),
        ),
        '/login?from=%2Fcontact',
      );
    });

    test('invite sur /help : accessible', () {
      expect(
        resolveRedirect(
          status: AuthStatus.unauthenticated,
          uri: Uri.parse('/help'),
        ),
        isNull,
      );
    });
  });
}
