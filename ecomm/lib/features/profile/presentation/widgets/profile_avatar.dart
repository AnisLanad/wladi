import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/media_url.dart';
import '../../../../shared/widgets/app_network_image.dart';

/// Composant Figma « Profile-pic » : photo ronde, ou initiale sur fond
/// `bg/main-subtle` à défaut.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({
    super.key,
    required this.name,
    this.url,
    this.size = 64,
  });

  final String name;
  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final resolved = resolveMediaUrl(url);
    final initial = name.trim().isEmpty
        ? '?'
        : name.trim().characters.first.toUpperCase();
    return SizedBox.square(
      dimension: size,
      child: ClipOval(
        child: resolved != null
            ? AppNetworkImage(
                url: resolved,
                placeholderIcon: Icons.person_outline,
                semanticLabel: 'Photo de profil',
              )
            : ColoredBox(
                color: AppColors.bgMainSubtle,
                child: Center(
                  child: Text(
                    initial,
                    style: AppTypography.header2.copyWith(
                      color: AppColors.textMain,
                      fontSize: size * 0.36,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
