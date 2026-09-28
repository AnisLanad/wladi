import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Option sélectionnable (tailles, marques, coupe...) : bordure de marque
/// quand elle est choisie, grisée quand [enabled] est faux.
class SelectableChip extends StatelessWidget {
  const SelectableChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.enabled = true,
    this.minWidth = 48,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;
  final double minWidth;

  @override
  Widget build(BuildContext context) {
    final borderColor = !enabled
        ? AppColors.borderDisabled
        : selected
        ? AppColors.borderMain
        : AppColors.borderPrimary;
    final textColor = !enabled
        ? AppColors.textDisabled
        : selected
        ? AppColors.textMain
        : AppColors.textPrimary;
    return Semantics(
      button: true,
      selected: selected,
      enabled: enabled,
      child: Material(
        color: selected && enabled
            ? AppColors.bgMainSubtle
            : AppColors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          side: BorderSide(color: borderColor),
        ),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: minWidth, minHeight: 36),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTypography.body2Medium.copyWith(
                  color: textColor,
                  decoration: enabled ? null : TextDecoration.lineThrough,
                  decorationColor: textColor,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Convertit un hex `#RRGGBB` du référentiel couleurs de l'API.
Color? parseHexColor(String hex) {
  final value = hex.replaceFirst('#', '').trim();
  if (value.length != 6) return null;
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? null : Color(0xFF000000 | parsed);
}

/// Pastille de couleur sélectionnable (couleurs du détail / des filtres).
class ColorSwatchDot extends StatelessWidget {
  const ColorSwatchDot({
    super.key,
    required this.hex,
    required this.name,
    required this.selected,
    this.onTap,
    this.enabled = true,
    this.size = 32,
  });

  final String hex;
  final String name;
  final bool selected;
  final VoidCallback? onTap;
  final bool enabled;
  final double size;

  @override
  Widget build(BuildContext context) {
    final color = parseHexColor(hex) ?? AppColors.bgTertiary;
    return Tooltip(
      message: name,
      child: Semantics(
        label: name,
        button: true,
        selected: selected,
        enabled: enabled,
        child: InkResponse(
          onTap: enabled ? onTap : null,
          radius: size * 0.7,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.borderMain : Colors.transparent,
                width: 2,
              ),
            ),
            child: Opacity(
              opacity: enabled ? 1 : 0.3,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.borderPrimary),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
