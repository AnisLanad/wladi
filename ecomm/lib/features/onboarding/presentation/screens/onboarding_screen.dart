import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/onboarding_provider.dart';

class _Slide {
  const _Slide(this.icon, this.title, this.text);

  final IconData icon;
  final String title;
  final String text;
}

/// Onboarding de première ouverture (to-do Figma « onboarding », écrans non
/// encore dessinés) : 3 slides, « Passer », puis [onDone].
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone});

  /// Appelé une fois le drapeau `onboarding_done` enregistré.
  final VoidCallback onDone;

  static const slides = [
    _Slide(
      Icons.storefront_outlined,
      'Bienvenue sur Lajouzi',
      'Parfums, beauté, maison, high-tech : des milliers de produits '
          'authentiques livrés partout en Algérie.',
    ),
    _Slide(
      Icons.payments_outlined,
      'Payez comme vous voulez',
      'À la livraison ou par virement CCP : nous vous appelons pour '
          'confirmer chaque commande avant l’envoi.',
    ),
    _Slide(
      Icons.local_shipping_outlined,
      'Suivez votre colis',
      'Livraison à domicile ou en point relais Yalidine, suivie étape par '
          'étape depuis l’application.',
    ),
  ];

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  bool get _isLast => _index == OnboardingScreen.slides.length - 1;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(onboardingDoneProvider.notifier).complete();
    if (mounted) widget.onDone();
  }

  void _next() {
    if (_isLast) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgSurface,
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 8, 0),
              child: _isLast
                  ? const SizedBox(height: 48)
                  : TextButton(
                      key: const Key('onboarding-skip'),
                      onPressed: _finish,
                      child: const Text('Passer'),
                    ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (index) => setState(() => _index = index),
              children: [
                for (final slide in OnboardingScreen.slides)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 160,
                          height: 160,
                          decoration: const BoxDecoration(
                            color: AppColors.bgMainSubtle,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            slide.icon,
                            size: 72,
                            color: AppColors.iconMain,
                          ),
                        ),
                        const SizedBox(height: 40),
                        Text(
                          slide.title,
                          textAlign: TextAlign.center,
                          style: AppTypography.header1.copyWith(
                            color: AppColors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          slide.text,
                          textAlign: TextAlign.center,
                          style: AppTypography.body1.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < OnboardingScreen.slides.length; i++)
                AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: i == _index ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index
                        ? AppColors.bgInverse
                        : AppColors.bgTertiary,
                    borderRadius: BorderRadius.circular(AppTheme.radiusPill),
                  ),
                ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.all(24),
            child: AppButton(
              key: const Key('onboarding-next'),
              label: _isLast ? 'Commencer' : 'Suivant',
              onPressed: _next,
            ),
          ),
        ],
      ),
    ),
  );
}
