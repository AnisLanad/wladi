import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../providers/onboarding_provider.dart';

class _Slide {
  const _Slide(this.title, this.text);

  final String title;
  final String text;
}

/// Onboarding de première ouverture (Figma Wladi 171:6715 → 171:6878) :
/// 4 slides illustrées, « Passer », puis [onDone].
///
/// Le parcours de création de compte qui suit dans le Figma (étapes 1 à 4,
/// enfants, centres d'intérêt, notifications, localisation) relève du
/// Module 14 de `PROGRESS.md`.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, required this.onDone, this.onStart});

  /// Appelé une fois le drapeau `onboarding_done` enregistré (« Passer »).
  final VoidCallback onDone;

  /// « Commencer » sur la dernière slide : création de compte (étape 1 du
  /// parcours Wladi). À défaut, [onDone].
  final VoidCallback? onStart;

  static const illustration = 'assets/images/onboarding_family.webp';

  static const slides = [
    _Slide(
      'Bienvenue chez WLADI',
      'Vêtements, fournitures scolaires, jouets et sport pour les enfants '
          'de 0 à 18 ans, dans une seule appli.',
    ),
    _Slide(
      'Grandir, trié par âge',
      'Dites-nous l’âge de vos enfants : nous vous montrons ce qui leur va, '
          'tailles, jouets et fournitures.',
    ),
    _Slide(
      'Ils peuvent tout devenir',
      'Petit astronaute, future artiste, star du foot ? Trouvez tout ce '
          'qu’ils aiment, aujourd’hui et demain.',
    ),
    _Slide(
      'Livré chez vous',
      'Commandez en quelques gestes, payez à la livraison et suivez votre '
          'commande jusqu’à votre porte.',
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

  Future<void> _finish({bool start = false}) async {
    await ref.read(onboardingDoneProvider.notifier).complete();
    if (!mounted) return;
    (start ? widget.onStart ?? widget.onDone : widget.onDone)();
  }

  void _next() {
    if (_isLast) {
      _finish(start: true);
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgPrimary,
    body: SafeArea(
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 8, 0),
              child: _isLast
                  ? const SizedBox(height: 48)
                  : AppButton.tertiary(
                      key: const Key('onboarding-skip'),
                      label: 'Passer',
                      size: AppButtonSize.small,
                      onPressed: _finish,
                    ),
            ),
          ),
          Expanded(
            child: PageView(
              controller: _controller,
              onPageChanged: (index) => setState(() => _index = index),
              children: [
                for (var i = 0; i < OnboardingScreen.slides.length; i++)
                  _SlideView(
                    slide: OnboardingScreen.slides[i],
                    index: i,
                    count: OnboardingScreen.slides.length,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
            child: AppButton(
              key: const Key('onboarding-next'),
              label: _isLast ? 'Commencer' : 'Suivant',
              trailingIcon: Icons.arrow_forward,
              onPressed: _next,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Indicateur de page (composant Figma `Page indicator` 170:6712).
class _PageIndicator extends StatelessWidget {
  const _PageIndicator({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisAlignment: MainAxisAlignment.center,
    spacing: 6,
    children: [
      for (var i = 0; i < count; i++)
        Container(
          width: i == index ? 48 : 8,
          height: 8,
          decoration: BoxDecoration(
            color: i == index ? AppColors.bgMain : AppColors.borderSecondary,
            borderRadius: BorderRadius.circular(AppTheme.radiusPill),
          ),
        ),
    ],
  );
}

class _SlideView extends StatelessWidget {
  const _SlideView({
    required this.slide,
    required this.index,
    required this.count,
  });

  final _Slide slide;
  final int index;
  final int count;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Expanded(
        child: Image.asset(
          OnboardingScreen.illustration,
          fit: BoxFit.contain,
          alignment: Alignment.bottomCenter,
          width: double.infinity,
          excludeFromSemantics: true,
        ),
      ),
      const SizedBox(height: 16),
      _PageIndicator(count: count, index: index),
      const SizedBox(height: 24),
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          spacing: 12,
          children: [
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: AppTypography.onboardingTitle,
            ),
            Text(
              slide.text,
              textAlign: TextAlign.center,
              style: AppTypography.body1.copyWith(
                fontSize: 16,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}
