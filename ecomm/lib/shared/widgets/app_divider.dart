import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Séparateur horizontal ; [thick] pour séparer des sections d'écran.
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.thick = false, this.indent = 0});

  final bool thick;
  final double indent;

  @override
  Widget build(BuildContext context) => Divider(
    height: thick ? 8 : 1,
    thickness: thick ? 8 : 1,
    indent: indent,
    endIndent: indent,
    color: thick ? AppColors.bgSecondary : AppColors.divider,
  );
}
