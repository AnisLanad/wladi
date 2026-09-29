import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Icône avec pastille de compteur (cloche des notifications non lues) ;
/// « 9+ » au-delà de 9, masquée à 0.
class BadgedIcon extends StatelessWidget {
  const BadgedIcon({super.key, required this.icon, required this.count});

  final IconData icon;
  final int count;

  @override
  Widget build(BuildContext context) => Badge(
    isLabelVisible: count > 0,
    backgroundColor: AppColors.alertErrorIcon,
    textColor: AppColors.textInverse,
    textStyle: AppTypography.captionBold,
    label: Text(count > 9 ? '9+' : '$count'),
    child: Icon(icon),
  );
}
