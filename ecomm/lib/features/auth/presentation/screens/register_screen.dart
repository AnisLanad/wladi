import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/validators.dart';
import '../../../../shared/widgets/content_page_link.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../data/auth_repository_impl.dart';
import '../../domain/auth_repository.dart';
import '../auth_error_messages.dart';
import '../providers/auth_form_controller.dart';
import '../widgets/auth_scaffold.dart';

/// Inscription (étape 1 sur 4 du parcours Wladi, Figma 173:6746) : prénom,
/// nom, email, téléphone (obligatoire), mot de passe, confirmation et CGU.
/// Mène à la vérification de l'email (étape 2), puis aux enfants (étape 3).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key, this.redirectTo});

  final String? redirectTo;

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();

  @override
  void dispose() {
    for (final c in [
      _firstName,
      _lastName,
      _email,
      _phone,
      _password,
      _confirm,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final email = _email.text.trim().toLowerCase();
    final ok = await ref
        .read(authFormControllerProvider(AuthForm.register).notifier)
        .submit(
          () => ref
              .read(authRepositoryProvider)
              .register(
                RegisterParams(
                  email: email,
                  password: _password.text,
                  firstName: _firstName.text,
                  lastName: _lastName.text,
                  phone: _phone.text,
                ),
              ),
        );
    if (ok && mounted) {
      // Une fois l'email vérifié, le routeur rejoint `from` : les étapes 3 et
      // 4 (enfants, centres d'intérêt) s'intercalent avant la destination.
      context.pushReplacementNamed(
        AppRoutes.verifyEmail,
        queryParameters: AppRoutes.query({
          'email': email,
          'from': AppRoutes.setupStart(widget.redirectTo),
        }),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authFormControllerProvider(AuthForm.register));
    final failure = state.failure;
    final enabled = !state.isLoading;

    return AuthScaffold(
      step: 1,
      title: 'Créons votre compte',
      subtitle: 'Pour retrouver vos favoris et suivre vos commandes.',
      errorMessage: authFormMessage(failure),
      children: [
        Form(
          key: _formKey,
          child: AutofillGroup(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: AppTextField(
                        controller: _firstName,
                        label: 'Prénom',
                        isRequired: true,
                        hint: 'Prénom',
                        enabled: enabled,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.givenName],
                        errorText: authFieldError(failure, 'first_name'),
                        validator: Validators.required,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AppTextField(
                        controller: _lastName,
                        label: 'Nom',
                        isRequired: true,
                        hint: 'Nom',
                        enabled: enabled,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.familyName],
                        errorText: authFieldError(failure, 'last_name'),
                        validator: Validators.required,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _email,
                  label: 'Adresse email',
                  isRequired: true,
                  hint: 'votre@email.com',
                  prefixIcon: Icons.mail_outline,
                  keyboardType: TextInputType.emailAddress,
                  enabled: enabled,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.email],
                  errorText: authFieldError(failure, 'email'),
                  validator: Validators.email,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _phone,
                  label: 'Téléphone',
                  isRequired: true,
                  hint: '05 55 12 34 56',
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  enabled: enabled,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  errorText: authFieldError(failure, 'phone'),
                  validator: Validators.phone,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _password,
                  label: 'Mot de passe',
                  isRequired: true,
                  hint: '8 caractères minimum',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  enabled: enabled,
                  textInputAction: TextInputAction.next,
                  autofillHints: const [AutofillHints.newPassword],
                  errorText: authFieldError(failure, 'password'),
                  validator: Validators.password,
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _confirm,
                  label: 'Confirmer le mot de passe',
                  isRequired: true,
                  hint: 'Saisissez-le à nouveau',
                  prefixIcon: Icons.lock_outline,
                  obscureText: true,
                  enabled: enabled,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      Validators.confirmPassword(v, _password.text),
                ),
                const SizedBox(height: 16),
                _TermsField(enabled: enabled),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        AppButton(
          label: 'Créer mon compte',
          isLoading: state.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: 8),
        AuthLinkRow(
          text: 'Déjà un compte ?',
          linkLabel: 'Se connecter',
          onTap: enabled
              ? () => context.canPop()
                    ? context.pop()
                    : context.goNamed(AppRoutes.login)
              : null,
        ),
      ],
    );
  }
}

/// Case « J'accepte les CGU », intégrée à la validation du formulaire.
class _TermsField extends StatelessWidget {
  const _TermsField({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) => FormField<bool>(
    initialValue: false,
    validator: (accepted) => accepted == true
        ? null
        : 'Vous devez accepter les conditions générales',
    builder: (field) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: enabled
              ? () => field.didChange(!(field.value ?? false))
              : null,
          borderRadius: BorderRadius.circular(8),
          child: Row(
            children: [
              Checkbox(
                key: const Key('terms-checkbox'),
                value: field.value ?? false,
                onChanged: enabled ? field.didChange : null,
                activeColor: AppColors.textMain,
                side: BorderSide(
                  color: field.hasError
                      ? AppColors.inputBorderError
                      : AppColors.inputBorder,
                ),
              ),
              Expanded(
                child: Text(
                  "J'accepte les conditions générales d'utilisation et la "
                  'politique de confidentialité',
                  style: AppTypography.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 12),
          child: Wrap(
            spacing: 16,
            children: const [
              ContentPageLink(slug: 'terms', label: 'Lire les CGU'),
              ContentPageLink(
                slug: 'privacy-policy',
                label: 'Politique de confidentialité',
              ),
            ],
          ),
        ),
        if (field.hasError)
          Padding(
            padding: const EdgeInsets.only(left: 12),
            child: Text(
              field.errorText!,
              style: AppTypography.body2.copyWith(color: AppColors.textError),
            ),
          ),
      ],
    ),
  );
}
