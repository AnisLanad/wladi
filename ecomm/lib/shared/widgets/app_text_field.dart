import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/app_typography.dart';

/// Champ de saisie du design system (états default / focus / error / disabled).
///
/// [obscureText] ajoute automatiquement le bouton afficher / masquer.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.isRequired = false,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffix,
    this.enabled = true,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.inputFormatters,
    this.maxLines = 1,
    this.onChanged,
    this.onSubmitted,
    this.validator,
    this.focusNode,
    this.readOnly = false,
    this.onTap,
    this.prefixText,
  });

  final TextEditingController? controller;
  final String? label;

  /// Ajoute l'astérisque des maquettes (« First Name * »).
  final bool isRequired;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final IconData? prefixIcon;
  final Widget? suffix;
  final bool enabled;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final int maxLines;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FormFieldValidator<String>? validator;
  final FocusNode? focusNode;

  /// Champ de sélection (wilaya, commune) : ouvre [onTap] au lieu du clavier.
  final bool readOnly;
  final VoidCallback? onTap;

  /// Préfixe fixe affiché dans le champ (« DZ +213 | »).
  final String? prefixText;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  // État purement visuel (afficher / masquer), pas de l'état métier.
  late bool _obscured = widget.obscureText;

  OutlineInputBorder _border(Color color, [double width = 1]) =>
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        borderSide: BorderSide(color: color, width: width),
      );

  @override
  Widget build(BuildContext context) {
    final field = TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      readOnly: widget.readOnly,
      onTap: widget.onTap,
      obscureText: _obscured,
      keyboardType: widget.keyboardType,
      textInputAction: widget.textInputAction,
      autofillHints: widget.autofillHints,
      inputFormatters: widget.inputFormatters,
      maxLines: widget.obscureText ? 1 : widget.maxLines,
      onChanged: widget.onChanged,
      onFieldSubmitted: widget.onSubmitted,
      validator: widget.validator,
      style: AppTypography.body1.copyWith(
        color: widget.enabled
            ? AppColors.inputText
            : AppColors.inputTextDisabled,
      ),
      cursorColor: AppColors.inputBorderFocus,
      decoration: InputDecoration(
        hintText: widget.hint,
        hintStyle: AppTypography.body1.copyWith(
          color: AppColors.inputPlaceholder,
        ),
        helperText: widget.helperText,
        helperStyle: AppTypography.body2.copyWith(color: AppColors.inputHelper),
        errorText: widget.errorText,
        errorStyle: AppTypography.body2.copyWith(color: AppColors.textError),
        errorMaxLines: 3,
        filled: true,
        fillColor: widget.enabled
            ? AppColors.inputBg
            : AppColors.inputBgDisabled,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        // Préfixe toujours visible (le `prefixText` natif n'apparaît qu'au focus).
        prefixIcon: widget.prefixText != null
            ? Padding(
                padding: const EdgeInsetsDirectional.only(start: 16, end: 4),
                child: Text(
                  widget.prefixText!,
                  style: AppTypography.body1.copyWith(
                    color: AppColors.inputPlaceholder,
                  ),
                ),
              )
            : widget.prefixIcon == null
            ? null
            : Icon(widget.prefixIcon, size: 20, color: AppColors.iconSecondary),
        prefixIconConstraints: widget.prefixText != null
            ? const BoxConstraints(minWidth: 0, minHeight: 0)
            : null,
        suffixIcon: widget.obscureText ? _visibilityToggle() : widget.suffix,
        border: _border(AppColors.inputBorder),
        enabledBorder: _border(AppColors.inputBorder),
        focusedBorder: _border(AppColors.inputBorderFocus, 1.5),
        errorBorder: _border(AppColors.inputBorderError),
        focusedErrorBorder: _border(AppColors.inputBorderError, 1.5),
        disabledBorder: _border(AppColors.inputBorderDisabled),
      ),
    );

    if (widget.label == null) return field;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text.rich(
          TextSpan(
            text: widget.label,
            children: [
              if (widget.isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.textError),
                ),
            ],
          ),
          style: AppTypography.body2Medium.copyWith(
            color: widget.enabled
                ? AppColors.inputLabel
                : AppColors.textDisabled,
          ),
        ),
        const SizedBox(height: 6),
        field,
      ],
    );
  }

  Widget _visibilityToggle() => IconButton(
    tooltip: _obscured ? 'Afficher le mot de passe' : 'Masquer le mot de passe',
    onPressed: widget.enabled
        ? () => setState(() => _obscured = !_obscured)
        : null,
    icon: Icon(
      _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      size: 20,
      color: AppColors.iconSecondary,
    ),
  );
}
