import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

enum AppButtonVariant { primary, secondary, tertiary }

enum AppButtonSize { medium, small }

/// Bouton du design system.
///
/// États default / hover / pressed / disabled gérés via [WidgetStateProperty].
/// `onPressed == null` ou [isLoading] → désactivé.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.size = AppButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.tertiary({
    super.key,
    required this.label,
    required this.onPressed,
    this.size = AppButtonSize.medium,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
    this.expand = false,
  }) : variant = AppButtonVariant.tertiary;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final AppButtonSize size;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;

  /// Occupe toute la largeur disponible.
  final bool expand;

  bool get _enabled => onPressed != null && !isLoading;

  @override
  Widget build(BuildContext context) {
    final height = size == AppButtonSize.medium ? 48.0 : 36.0;
    final textStyle = size == AppButtonSize.medium
        ? AppTypography.body1Medium
        : AppTypography.body2Medium;

    final style = ButtonStyle(
      minimumSize: WidgetStatePropertyAll(
        Size(expand ? double.infinity : 0, height),
      ),
      fixedSize: WidgetStatePropertyAll(Size.fromHeight(height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20),
      ),
      textStyle: WidgetStatePropertyAll(textStyle),
      elevation: const WidgetStatePropertyAll(0),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        ),
      ),
      backgroundColor: WidgetStateProperty.resolveWith(_background),
      foregroundColor: WidgetStateProperty.resolveWith(_foreground),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      side: WidgetStateProperty.resolveWith(_border),
    );

    return Semantics(
      button: true,
      enabled: _enabled,
      child: TextButton(
        onPressed: _enabled ? onPressed : null,
        style: style,
        child: isLoading ? _loader() : _content(),
      ),
    );
  }

  Widget _content() {
    final text = Text(label, maxLines: 1, overflow: TextOverflow.ellipsis);
    if (icon == null && trailingIcon == null) return text;
    final iconSize = size == AppButtonSize.medium ? 20.0 : 16.0;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: iconSize),
          const SizedBox(width: 8),
        ],
        Flexible(child: text),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: iconSize),
        ],
      ],
    );
  }

  Widget _loader() => SizedBox.square(
    dimension: 18,
    child: CircularProgressIndicator(
      strokeWidth: 2,
      color: _foreground(const {}),
    ),
  );

  Color _background(Set<WidgetState> states) {
    final disabled = states.contains(WidgetState.disabled);
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    return switch (variant) {
      AppButtonVariant.primary =>
        disabled
            ? (isLoading
                  ? AppColors.buttonPrimaryBg
                  : AppColors.buttonPrimaryBgDisabled)
            : pressed
            ? AppColors.buttonPrimaryBgPressed
            : hovered
            ? AppColors.buttonPrimaryBgHover
            : AppColors.buttonPrimaryBg,
      AppButtonVariant.secondary =>
        disabled
            ? AppColors.buttonSecondaryBgDisabled
            : pressed
            ? AppColors.buttonSecondaryBgPressed
            : hovered
            ? AppColors.buttonSecondaryBgHover
            : AppColors.buttonSecondaryBg,
      AppButtonVariant.tertiary =>
        disabled
            ? Colors.transparent
            : pressed
            ? AppColors.buttonTertiaryBgPressed
            : hovered
            ? AppColors.buttonTertiaryBgHover
            : Colors.transparent,
    };
  }

  Color _foreground(Set<WidgetState> states) {
    final disabled = states.contains(WidgetState.disabled) && !isLoading;
    final pressed = states.contains(WidgetState.pressed);
    final hovered = states.contains(WidgetState.hovered);
    return switch (variant) {
      AppButtonVariant.primary =>
        disabled
            ? AppColors.buttonPrimaryTextDisabled
            : AppColors.buttonPrimaryText,
      AppButtonVariant.secondary =>
        disabled
            ? AppColors.buttonSecondaryTextDisabled
            : AppColors.buttonSecondaryText,
      AppButtonVariant.tertiary =>
        disabled
            ? AppColors.buttonTertiaryTextDisabled
            : pressed
            ? AppColors.buttonTertiaryTextPressed
            : hovered
            ? AppColors.buttonTertiaryTextHover
            : AppColors.buttonTertiaryText,
    };
  }

  BorderSide? _border(Set<WidgetState> states) {
    if (variant != AppButtonVariant.secondary) return BorderSide.none;
    return BorderSide(
      color: states.contains(WidgetState.disabled)
          ? AppColors.buttonSecondaryBorderDisabled
          : AppColors.buttonSecondaryBorder,
    );
  }
}
