import 'package:flutter/material.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/step_label.dart';

/// Mise en page des étapes du parcours Wladi (Figma 173:6905 → 174:6973) :
/// barre « Étape n sur 4 », titre, sous-titre, contenu défilant et actions
/// fixées en bas de l'écran.
class SetupScaffold extends StatelessWidget {
  const SetupScaffold({
    super.key,
    required this.title,
    this.subtitle,
    this.step,
    this.error,
    this.showBack = true,
    required this.body,
    required this.actions,
  });

  final String title;
  final String? subtitle;
  final int? step;
  final Object? error;
  final bool showBack;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgPrimary,
    appBar: AppBar(
      automaticallyImplyLeading: showBack,
      backgroundColor: AppColors.bgPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      actions: [if (step != null) StepLabel(step: step!)],
    ),
    body: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(title, style: AppTypography.header1),
                  if (subtitle != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      subtitle!,
                      style: AppTypography.body1.copyWith(
                        fontSize: 16,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                  const SizedBox(height: 24),
                  if (error != null) ...[
                    AppAlert.error(message: errorMessage(error!)),
                    const SizedBox(height: 16),
                  ],
                  body,
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: actions,
            ),
          ),
        ],
      ),
    ),
  );

  static String errorMessage(Object error) =>
      error is Failure ? error.message : 'Une erreur est survenue. Réessayez.';
}
