import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/router/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Lien vers une page de contenu administrable (`/pages/:slug`, Module 9) :
/// CGU, politique de retour, confidentialité...
class ContentPageLink extends StatelessWidget {
  const ContentPageLink({
    super.key,
    required this.slug,
    this.label = 'Lire la politique complète',
  });

  final String slug;
  final String label;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.centerLeft,
    child: TextButton(
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 36),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      onPressed: () => context.pushNamed(
        AppRoutes.contentPage,
        pathParameters: {'slug': slug},
      ),
      child: Text(
        label,
        style: AppTypography.body2Medium.copyWith(
          color: AppColors.textMain,
          decoration: TextDecoration.underline,
          decorationColor: AppColors.textMain,
        ),
      ),
    ),
  );
}
