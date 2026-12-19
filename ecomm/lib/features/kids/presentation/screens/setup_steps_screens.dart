import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_logo.dart';

/// Écran d'invitation plein écran (illustration, titre, texte, deux actions)
/// des fins de parcours Wladi.
class _PromptScreen extends StatelessWidget {
  const _PromptScreen({
    required this.visual,
    required this.title,
    required this.text,
    required this.primaryKey,
    required this.primaryLabel,
    required this.onPrimary,
    this.secondaryLabel,
    this.onSecondary,
    this.primaryIcon,
    this.busy = false,
  });

  final Widget visual;
  final String title;
  final String text;
  final Key primaryKey;
  final String primaryLabel;
  final VoidCallback onPrimary;
  final IconData? primaryIcon;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final bool busy;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgPrimary,
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Spacer(),
            Center(child: visual),
            const SizedBox(height: 40),
            Text(
              title,
              textAlign: TextAlign.center,
              style: AppTypography.header1,
            ),
            const SizedBox(height: 12),
            Text(
              text,
              textAlign: TextAlign.center,
              style: AppTypography.body1.copyWith(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
            const Spacer(),
            AppButton(
              key: primaryKey,
              label: primaryLabel,
              trailingIcon: primaryIcon,
              isLoading: busy,
              onPressed: onPrimary,
            ),
            if (secondaryLabel != null) ...[
              const SizedBox(height: 8),
              AppButton.tertiary(
                label: secondaryLabel!,
                expand: true,
                onPressed: busy ? null : onSecondary,
              ),
            ],
          ],
        ),
      ),
    ),
  );
}

class _IconBadge extends StatelessWidget {
  const _IconBadge(this.icon);

  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 160,
    height: 160,
    decoration: const BoxDecoration(
      color: AppColors.bgAccentSubtle,
      shape: BoxShape.circle,
    ),
    child: Icon(icon, size: 72, color: AppColors.textAccent),
  );
}

/// « Ne ratez aucune bonne affaire » (Figma 174:6871) : autorisation des
/// notifications push. [onEnable] demande l'autorisation au système.
class SetupNotificationsScreen extends StatefulWidget {
  const SetupNotificationsScreen({
    super.key,
    required this.onEnable,
    required this.onNext,
  });

  final Future<void> Function() onEnable;
  final VoidCallback onNext;

  @override
  State<SetupNotificationsScreen> createState() =>
      _SetupNotificationsScreenState();
}

class _SetupNotificationsScreenState extends State<SetupNotificationsScreen> {
  // Attente de la réponse système : état d'interface, pas d'état métier.
  bool _busy = false;

  Future<void> _enable() async {
    setState(() => _busy = true);
    try {
      await widget.onEnable();
    } catch (_) {
      // Refus ou erreur du système : le parcours continue sans notifications.
    } finally {
      if (mounted) {
        setState(() => _busy = false);
        widget.onNext();
      }
    }
  }

  @override
  Widget build(BuildContext context) => _PromptScreen(
    visual: const _IconBadge(Icons.notifications_active_outlined),
    title: 'Ne ratez aucune bonne affaire',
    text:
        'Suivez vos commandes, les offres de la rentrée et les nouveautés '
        'pour l’âge de vos enfants.',
    primaryKey: const Key('setup-notifications-enable'),
    primaryLabel: 'Activer les notifications',
    onPrimary: _enable,
    busy: _busy,
    secondaryLabel: 'Plus tard',
    onSecondary: widget.onNext,
  );
}

/// « Où livrer ? » (Figma 174:6922) : ajout de l'adresse de livraison pour
/// connaître délais et frais. La géolocalisation du Figma n'est pas proposée :
/// l'adresse est saisie (wilaya / commune) dans le formulaire du Module 6.
class SetupAddressScreen extends StatelessWidget {
  const SetupAddressScreen({
    super.key,
    required this.onAddAddress,
    required this.onNext,
  });

  final VoidCallback onAddAddress;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) => _PromptScreen(
    visual: const _IconBadge(Icons.location_on_outlined),
    title: 'Où devons-nous livrer ?',
    text:
        'Indiquez votre adresse pour voir les délais et frais de livraison '
        'de votre région.',
    primaryKey: const Key('setup-address-add'),
    primaryLabel: 'Ajouter mon adresse',
    onPrimary: onAddAddress,
    secondaryLabel: 'Plus tard',
    onSecondary: onNext,
  );
}

/// « Tout est prêt ! » (Figma 174:6973).
class SetupDoneScreen extends StatelessWidget {
  const SetupDoneScreen({super.key, required this.onFinish});

  final VoidCallback onFinish;

  @override
  Widget build(BuildContext context) => _PromptScreen(
    visual: const AppLogo(markOnly: true, height: 132),
    title: 'Tout est prêt !',
    text: 'Votre WLADI est prêt. Trouvons ce qui va leur plaire.',
    primaryKey: const Key('setup-done'),
    primaryLabel: 'C’est parti',
    primaryIcon: Icons.arrow_forward,
    onPrimary: onFinish,
  );
}
