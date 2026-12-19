import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/social/firebase_social_sign_in.dart';
import '../auth_error_messages.dart';
import '../providers/auth_form_controller.dart';
import '../providers/auth_provider.dart';
import '../widgets/auth_scaffold.dart';
import '../widgets/social_sign_in.dart';

/// Connexion email + mot de passe ou avec Google (maquette « Greetings!
/// Welcome to luxury clothing shop »). Après succès, le routeur rejoint
/// [redirectTo].
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key, this.redirectTo});

  /// Route à rejoindre après connexion.
  final String? redirectTo;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Web : la fenêtre Google doit s'ouvrir aussitôt après le clic.
    ref.read(socialSignInProvider).prepare();
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    ref.read(authFormControllerProvider(AuthForm.google).notifier).clearError();
    final controller = ref.read(
      authFormControllerProvider(AuthForm.login).notifier,
    );
    final email = _email.text.trim().toLowerCase();
    await controller.submit(
      () => ref
          .read(authProvider.notifier)
          .signIn(email: email, password: _password.text),
    );
    // Succès : la redirection go_router (statut authenticated) prend le relais.
    if (!mounted) return;
    final failure = ref
        .read(authFormControllerProvider(AuthForm.login))
        .failure;
    if (failure?.code == AuthErrorCodes.emailNotVerified) {
      controller.clearError();
      context.pushNamed(
        AppRoutes.verifyEmail,
        queryParameters: AppRoutes.query({
          'email': email,
          'from': widget.redirectTo,
        }),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    ref.read(authFormControllerProvider(AuthForm.login).notifier).clearError();
    // Succès : la redirection go_router prend le relais ; annulation : rien.
    await ref
        .read(authFormControllerProvider(AuthForm.google).notifier)
        .submit(() => ref.read(authProvider.notifier).signInWithGoogle());
  }

  void _continueAsGuest() {
    final from = widget.redirectTo;
    // Une route protégée renverrait aussitôt ici : on retourne à l'accueil.
    if (from == null || AppRoutes.isProtected(Uri.parse(from).path)) {
      context.goNamed(AppRoutes.home);
    } else {
      context.go(from);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.login));
    final google = ref.watch(authFormControllerProvider(AuthForm.google));
    final failure = state.failure;
    final busy = state.isLoading || google.isLoading;
    final from = AppRoutes.query({'from': widget.redirectTo});

    return AuthScaffold(
      title: 'Bonjour ! Bienvenue chez Wladi',
      subtitle:
          'Connectez-vous pour retrouver votre panier, vos favoris et '
          'vos commandes.',
      leading: IconButton(
        tooltip: 'Continuer sans compte',
        icon: const Icon(Icons.close),
        onPressed: _continueAsGuest,
      ),
      errorMessage: authFormMessage(failure) ?? google.failure?.message,
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _email,
                  label: 'Adresse email',
                  hint: 'votre@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  enabled: !busy,
                  errorText: authFieldError(failure, 'email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: 'Mot de passe',
                  hint: 'Votre mot de passe',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.password],
                  enabled: !busy,
                  errorText: authFieldError(failure, 'password'),
                  validator: Validators.required,
                  onSubmitted: (_) => _submit(),
                ),
              ],
            ),
          ),
        ),
        Align(
          alignment: Alignment.centerRight,
          child: AppButton.tertiary(
            label: 'Mot de passe oublié ?',
            size: AppButtonSize.small,
            onPressed: busy
                ? null
                : () => context.pushNamed(
                    AppRoutes.forgotPassword,
                    queryParameters: AppRoutes.query({
                      'email': _email.text.trim(),
                    }),
                  ),
          ),
        ),
        const SizedBox(height: 16),
        AppButton(
          label: 'Se connecter',
          isLoading: state.isLoading,
          onPressed: google.isLoading ? null : _submit,
        ),
        const SizedBox(height: 12),
        const AuthOrDivider(),
        const SizedBox(height: 12),
        SocialSignInButton.google(
          key: const Key('login-google'),
          isLoading: google.isLoading,
          onPressed: state.isLoading ? null : _signInWithGoogle,
        ),
        const SizedBox(height: 8),
        AuthLinkRow(
          text: 'Pas encore de compte ?',
          linkLabel: "S'inscrire",
          onTap: busy
              ? null
              : () => context.pushNamed(
                  AppRoutes.register,
                  queryParameters: from,
                ),
        ),
        const SizedBox(height: 24),
        Center(
          child: AppButton.tertiary(
            label: 'Continuer sans compte',
            onPressed: busy ? null : _continueAsGuest,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Sans compte, vous pouvez parcourir le catalogue. La connexion est '
          'nécessaire pour commander.',
          textAlign: TextAlign.center,
          style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        ),
      ],
    );
  }
}
