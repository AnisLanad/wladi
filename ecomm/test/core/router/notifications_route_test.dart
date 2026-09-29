import 'package:ecomm/core/router/app_router.dart';
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('/notifications est protegee', () {
    expect(AppRoutes.isProtected('/notifications'), isTrue);
  });

  test('invite sur /notifications -> /login avec from', () {
    expect(
      resolveRedirect(
        status: AuthStatus.unauthenticated,
        uri: Uri.parse('/notifications'),
      ),
      '/login?from=%2Fnotifications',
    );
  });

  test('connecte sur /notifications -> pas de redirection', () {
    expect(
      resolveRedirect(
        status: AuthStatus.authenticated,
        uri: Uri.parse('/notifications'),
      ),
      isNull,
    );
  });
}
