import 'package:ecomm/core/router/app_router.dart' show resolveRedirect;
import 'package:ecomm/core/router/app_routes.dart';
import 'package:ecomm/features/auth/domain/auth_status.dart';
import 'package:ecomm/features/auth/presentation/providers/auth_provider.dart';
import 'package:ecomm/features/auth/presentation/screens/forgot_password_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/login_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/register_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/reset_code_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/reset_password_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/reset_success_screen.dart';
import 'package:ecomm/features/auth/presentation/screens/verify_email_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

/// Routeur minimal pour les tests de widgets de la feature auth : reprend la
/// logique de redirection de `appRouterProvider` (splash + statut) avec des
/// pages factices pour /splash et / (les onglets ne sont pas nécessaires ici).
final testAuthRouterProvider = Provider<GoRouter>((ref) {
  final authListenable = ValueNotifier<AuthStatus>(
    ref.read(authStatusProvider),
  );
  ref.listen<AuthStatus>(
    authStatusProvider,
    (_, next) => authListenable.value = next,
  );
  ref.onDispose(authListenable.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.path(AppRoutes.login),
    refreshListenable: authListenable,
    redirect: (context, state) =>
        resolveRedirect(status: authListenable.value, uri: state.uri),
    routes: [
      GoRoute(
        name: AppRoutes.splash,
        path: AppRoutes.path(AppRoutes.splash),
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('SPLASH'))),
      ),
      GoRoute(
        name: AppRoutes.home,
        path: AppRoutes.path(AppRoutes.home),
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('HOME'))),
      ),
      GoRoute(
        name: AppRoutes.login,
        path: AppRoutes.path(AppRoutes.login),
        builder: (context, state) =>
            LoginScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      GoRoute(
        name: AppRoutes.register,
        path: AppRoutes.path(AppRoutes.register),
        builder: (context, state) =>
            RegisterScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      GoRoute(
        name: AppRoutes.verifyEmail,
        path: AppRoutes.path(AppRoutes.verifyEmail),
        builder: (context, state) =>
            VerifyEmailScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(
        name: AppRoutes.forgotPassword,
        path: AppRoutes.path(AppRoutes.forgotPassword),
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(
        name: AppRoutes.resetCode,
        path: AppRoutes.path(AppRoutes.resetCode),
        builder: (context, state) =>
            ResetCodeScreen(email: state.uri.queryParameters['email'] ?? ''),
      ),
      GoRoute(
        name: AppRoutes.resetPassword,
        path: AppRoutes.path(AppRoutes.resetPassword),
        builder: (context, state) => ResetPasswordScreen(
          email: state.uri.queryParameters['email'] ?? '',
          code: state.uri.queryParameters['code'] ?? '',
        ),
      ),
      GoRoute(
        name: AppRoutes.resetSuccess,
        path: AppRoutes.path(AppRoutes.resetSuccess),
        builder: (context, state) => const ResetSuccessScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
