import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

enum AppAlertType { success, warning, error }

/// Bandeau d'alerte : fond `-50`, bordure / icône / texte `-600`.
class AppAlert extends StatelessWidget {
  const AppAlert({
    super.key,
    required this.type,
    required this.message,
    this.title,
    this.onClose,
  });

  const AppAlert.success({
    super.key,
    required this.message,
    this.title,
    this.onClose,
  }) : type = AppAlertType.success;

  const AppAlert.warning({
    super.key,
    required this.message,
    this.title,
    this.onClose,
  }) : type = AppAlertType.warning;

  const AppAlert.error({
    super.key,
    required this.message,
    this.title,
    this.onClose,
  }) : type = AppAlertType.error;

  final AppAlertType type;
  final String message;
  final String? title;
  final VoidCallback? onClose;

  ({Color bg, Color border, Color icon, Color text, IconData glyph})
  get _palette => switch (type) {
    AppAlertType.success => (
      bg: AppColors.alertSuccessBg,
      border: AppColors.alertSuccessBorder,
      icon: AppColors.alertSuccessIcon,
      text: AppColors.alertSuccessText,
      glyph: Icons.check_circle_outline,
    ),
    AppAlertType.warning => (
      bg: AppColors.alertWarningBg,
      border: AppColors.alertWarningBorder,
      icon: AppColors.alertWarningIcon,
      text: AppColors.alertWarningText,
      glyph: Icons.warning_amber_rounded,
    ),
    AppAlertType.error => (
      bg: AppColors.alertErrorBg,
      border: AppColors.alertErrorBorder,
      icon: AppColors.alertErrorIcon,
      text: AppColors.alertErrorText,
      glyph: Icons.error_outline,
    ),
  };

  @override
  Widget build(BuildContext context) {
    final p = _palette;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: p.bg,
          border: Border.all(color: p.border),
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(p.glyph, size: 20, color: p.icon),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (title != null)
                    Text(
                      title!,
                      style: AppTypography.body1Bold.copyWith(color: p.text),
                    ),
                  Text(
                    message,
                    style: AppTypography.body2.copyWith(color: p.text),
                  ),
                ],
              ),
            ),
            if (onClose != null)
              InkResponse(
                onTap: onClose,
                radius: 16,
                child: Icon(Icons.close, size: 18, color: p.icon),
              ),
          ],
        ),
      ),
    );
  }
}
