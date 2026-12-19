import 'package:flutter/material.dart';

import '../../shared/widgets/app_logo.dart';
import '../theme/app_colors.dart';

/// Affiché pendant la restauration de session (`AuthStatus.unknown`).
///
/// Figma Wladi 171:6687 : fond bleu de marque, icône et mot-symbole blancs.
/// L'icône reste centrée, à la taille du splash natif (transition sans saut).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgMain,
    body: SafeArea(
      child: Stack(
        children: [
          const Center(
            child: AppLogo(
              markOnly: true,
              height: 96,
              color: AppColors.iconInverse,
            ),
          ),
          const Align(
            alignment: Alignment(0, 0.32),
            child: AppLogo(height: 40, color: AppColors.iconInverse),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 48),
              child: SizedBox.square(
                dimension: 24,
                child: const CircularProgressIndicator(
                  strokeWidth: 3,
                  color: AppColors.iconInverse,
                  semanticsLabel: 'Chargement',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
