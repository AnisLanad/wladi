import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Indicateur de chargement centré.
class Loader extends StatelessWidget {
  const Loader({super.key, this.size = 32});

  final double size;

  @override
  Widget build(BuildContext context) => Center(
    child: SizedBox.square(
      dimension: size,
      child: const CircularProgressIndicator(
        strokeWidth: 3,
        color: AppColors.loader,
        semanticsLabel: 'Chargement',
      ),
    ),
  );
}
