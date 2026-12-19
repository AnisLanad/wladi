import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../core/theme/app_colors.dart';

/// Logo Wladi (Figma Wladi, composants `Logo` 164:6948, `icon` 170:6688 et
/// `Arabic` 170:6690) : mot-symbole « WLADI », icône seule avec [markOnly],
/// ou mot-symbole arabe « ولادي » avec [arabic]. Bleu de marque par défaut.
class AppLogo extends StatelessWidget {
  const AppLogo({
    super.key,
    this.height = 24,
    this.color = AppColors.iconMain,
    this.markOnly = false,
    this.arabic = false,
  });

  static const fullAsset = 'assets/icons/logo.svg';
  static const markAsset = 'assets/icons/logo_mark.svg';
  static const arabicAsset = 'assets/icons/logo_ar.svg';

  final double height;
  final Color color;
  final bool markOnly;
  final bool arabic;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    markOnly
        ? markAsset
        : arabic
        ? arabicAsset
        : fullAsset,
    height: height,
    colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
    semanticsLabel: 'Wladi',
  );
}
