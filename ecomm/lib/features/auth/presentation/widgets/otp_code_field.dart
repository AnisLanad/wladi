import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';

/// Saisie d'un code à [length] chiffres affiché en cases.
///
/// Un seul `TextField` invisible porte la saisie (collage, autofill SMS/email
/// et effacement fonctionnent nativement) ; les cases ne font qu'afficher.
class OtpCodeField extends StatefulWidget {
  const OtpCodeField({
    super.key,
    required this.controller,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    this.onCompleted,
    this.onChanged,
  });

  final TextEditingController controller;
  final int length;
  final bool hasError;
  final bool enabled;
  final ValueChanged<String>? onCompleted;
  final ValueChanged<String>? onChanged;

  @override
  State<OtpCodeField> createState() => _OtpCodeFieldState();
}

class _OtpCodeFieldState extends State<OtpCodeField> {
  // État purement visuel (focus), pas de l'état métier.
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_rebuild);
    widget.controller.addListener(_rebuild);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focusNode.dispose();
    super.dispose();
  }

  void _rebuild() => setState(() {});

  Color _borderColor(int index, String value) {
    if (!widget.enabled) return AppColors.inputBorderDisabled;
    if (widget.hasError) return AppColors.inputBorderError;
    final active =
        _focusNode.hasFocus &&
        index == value.length.clamp(0, widget.length - 1);
    return active ? AppColors.inputBorderFocus : AppColors.inputBorder;
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.controller.text;
    return Semantics(
      label: 'Code de vérification à ${widget.length} chiffres',
      textField: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: widget.enabled ? _focusNode.requestFocus : null,
        child: Stack(
          children: [
            Row(
              children: [
                for (var i = 0; i < widget.length; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: AspectRatio(
                      aspectRatio: 0.85,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: widget.enabled
                              ? AppColors.inputBg
                              : AppColors.inputBgDisabled,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _borderColor(i, value),
                            width: 1.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            i < value.length ? value[i] : '',
                            style: AppTypography.header2.copyWith(
                              color: AppColors.inputText,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Positioned.fill(
              child: Opacity(
                opacity: 0,
                child: TextField(
                  key: const Key('otp-input'),
                  controller: widget.controller,
                  focusNode: _focusNode,
                  enabled: widget.enabled,
                  autofocus: true,
                  keyboardType: TextInputType.number,
                  autofillHints: const [AutofillHints.oneTimeCode],
                  maxLength: widget.length,
                  showCursor: false,
                  enableInteractiveSelection: false,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(counterText: ''),
                  onChanged: (code) {
                    widget.onChanged?.call(code);
                    if (code.length == widget.length) {
                      widget.onCompleted?.call(code);
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
