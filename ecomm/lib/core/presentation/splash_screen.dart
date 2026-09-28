import 'package:flutter/material.dart';

import '../../shared/widgets/loader.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// Affiché pendant la restauration de session (`AuthStatus.unknown`).
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgSurface,
    body: SafeArea(
      child: Column(
        children: [
          const Spacer(),
          Text(
            'Lajouzi',
            style: AppTypography.display3.copyWith(color: AppColors.textMain),
          ),
          const Spacer(),
          const Padding(
            padding: EdgeInsets.only(bottom: 48),
            child: Loader(size: 24),
          ),
        ],
      ),
    ),
  );
}
