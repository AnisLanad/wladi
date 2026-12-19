import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/config/app_config.dart';
import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../domain/profile_entities.dart';
import '../providers/profile_providers.dart';
import '../widgets/delete_account_dialog.dart';
import '../widgets/profile_menu.dart';

/// Paramètres : compte (mot de passe, adresses), préférences (langue des
/// communications, notifications push / email / SMS), aide et mentions
/// légales, version de l'app, déconnexion et suppression du compte.
class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({
    super.key,
    this.hasPassword = true,
    this.onChangePassword,
    this.onOpenAddresses,
    this.onOpenHelp,
    this.onContact,
    this.onOpenPage,
    this.onSignOut,
    this.onAccountDeleted,
  });

  /// Faux pour un compte créé avec Google sans mot de passe défini.
  final bool hasPassword;
  final VoidCallback? onChangePassword;
  final VoidCallback? onOpenAddresses;
  final VoidCallback? onOpenHelp;
  final VoidCallback? onContact;

  /// Ouvre une page de contenu (`ContentSlugs`).
  final ValueChanged<String>? onOpenPage;
  final Future<void> Function()? onSignOut;

  /// Compte anonymisé côté serveur : purge de la session locale.
  final Future<void> Function()? onAccountDeleted;

  Future<void> _savePreferences(
    BuildContext context,
    WidgetRef ref,
    UserPreferences next,
  ) async {
    try {
      await ref.read(preferencesProvider.notifier).save(next);
    } on Failure catch (failure) {
      if (context.mounted) showAppSnackBar(context, failure.message);
    }
  }

  Future<void> _pickLanguage(
    BuildContext context,
    WidgetRef ref,
    UserPreferences prefs,
  ) async {
    final language = await showModalBottomSheet<AppLanguage>(
      context: context,
      builder: (context) => SafeArea(
        child: RadioGroup<AppLanguage>(
          groupValue: prefs.language,
          onChanged: (value) => Navigator.of(context).pop(value),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final language in AppLanguage.values)
                RadioListTile<AppLanguage>(
                  value: language,
                  title: Text(language.label),
                ),
            ],
          ),
        ),
      ),
    );
    if (language != null && language != prefs.language && context.mounted) {
      await _savePreferences(context, ref, prefs.copyWith(language: language));
    }
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Se déconnecter ?'),
        content: const Text(
          'Vous pourrez vous reconnecter à tout moment avec votre email.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
    if (confirmed == true) await onSignOut?.call();
  }

  Future<void> _deleteAccount(BuildContext context) async {
    final deleted = await showDeleteAccountDialog(
      context,
      hasPassword: hasPassword,
    );
    if (deleted == true) await onAccountDeleted?.call();
  }

  Widget _switch(bool value, ValueChanged<bool>? onChanged, String key) =>
      Switch(key: Key(key), value: value, onChanged: onChanged);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final prefsAsync = ref.watch(preferencesProvider);
    final prefs = prefsAsync.valueOrNull;
    void save(UserPreferences next) => _savePreferences(context, ref, next);

    return Scaffold(
      appBar: AppBar(title: const Text('Paramètres')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(12, 16, 12, 32),
        children: [
          ProfileMenuCard(
            title: 'Compte',
            items: [
              ProfileMenuItem(
                key: const Key('settings-password'),
                icon: Icons.lock_outline,
                label: hasPassword
                    ? 'Changer le mot de passe'
                    : 'Définir un mot de passe',
                onTap: onChangePassword,
              ),
              ProfileMenuItem(
                key: const Key('settings-addresses'),
                icon: Icons.location_on_outlined,
                label: 'Mes adresses',
                onTap: onOpenAddresses,
              ),
            ],
          ),
          const SizedBox(height: 24),
          ProfileMenuCard(
            title: 'Préférences',
            items: [
              ProfileMenuItem(
                key: const Key('settings-language'),
                icon: Icons.translate,
                label: 'Langue des communications',
                subtitle: 'Emails et notifications',
                onTap: prefs == null
                    ? null
                    : () => _pickLanguage(context, ref, prefs),
                trailing: Text(
                  prefs?.language.label ?? '…',
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              ProfileMenuItem(
                icon: Icons.notifications_none,
                label: 'Notifications push',
                subtitle: 'Suivi de commande, promotions',
                trailing: _switch(
                  prefs?.notifyPush ?? false,
                  prefs == null
                      ? null
                      : (v) => save(prefs.copyWith(notifyPush: v)),
                  'settings-push',
                ),
              ),
              ProfileMenuItem(
                icon: Icons.mail_outline,
                label: 'Notifications par email',
                trailing: _switch(
                  prefs?.notifyEmail ?? false,
                  prefs == null
                      ? null
                      : (v) => save(prefs.copyWith(notifyEmail: v)),
                  'settings-email',
                ),
              ),
              ProfileMenuItem(
                icon: Icons.sms_outlined,
                label: 'Notifications par SMS',
                trailing: _switch(
                  prefs?.notifySms ?? false,
                  prefs == null
                      ? null
                      : (v) => save(prefs.copyWith(notifySms: v)),
                  'settings-sms',
                ),
              ),
            ],
          ),
          if (prefsAsync.hasError && prefs == null)
            Padding(
              padding: const EdgeInsets.only(top: 8, left: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Préférences indisponibles.',
                      style: AppTypography.body2.copyWith(
                        color: AppColors.textError,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => ref.invalidate(preferencesProvider),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 24),
          ProfileMenuCard(
            title: 'Aide et informations',
            items: [
              ProfileMenuItem(
                key: const Key('settings-help'),
                icon: Icons.help_outline,
                label: 'Aide et FAQ',
                onTap: onOpenHelp,
              ),
              ProfileMenuItem(
                key: const Key('settings-contact'),
                icon: Icons.chat_bubble_outline,
                label: 'Nous contacter',
                onTap: onContact,
              ),
              ProfileMenuItem(
                icon: Icons.description_outlined,
                label: 'Conditions générales',
                onTap: () => onOpenPage?.call(ContentSlugs.terms),
              ),
              ProfileMenuItem(
                icon: Icons.privacy_tip_outlined,
                label: 'Politique de confidentialité',
                onTap: () => onOpenPage?.call(ContentSlugs.privacyPolicy),
              ),
              ProfileMenuItem(
                icon: Icons.gavel_outlined,
                label: 'Mentions légales',
                onTap: () => onOpenPage?.call(ContentSlugs.legalNotice),
              ),
              ProfileMenuItem(
                icon: Icons.person_remove_outlined,
                label: 'Suppression du compte',
                onTap: () => onOpenPage?.call(ContentSlugs.accountDeletion),
              ),
              const ProfileMenuItem(
                icon: Icons.info_outline,
                label: 'Version de l’application',
                trailing: Text(AppConfig.appVersion),
              ),
            ],
          ),
          const SizedBox(height: 32),
          AppButton.secondary(
            key: const Key('settings-sign-out'),
            label: 'Se déconnecter',
            icon: Icons.logout,
            onPressed: onSignOut == null
                ? null
                : () => _confirmSignOut(context),
          ),
          const SizedBox(height: 8),
          Center(
            child: AppButton.tertiary(
              key: const Key('settings-delete-account'),
              label: 'Supprimer mon compte',
              onPressed: () => _deleteAccount(context),
            ),
          ),
        ],
      ),
    );
  }
}
