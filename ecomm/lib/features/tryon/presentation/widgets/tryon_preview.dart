import 'dart:async';

import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';

/// Aperçu 3:4 : mannequin nu, rendu IA (zoomable) ou attente animée.
class TryOnPreview extends StatelessWidget {
  const TryOnPreview({
    super.key,
    required this.mannequinUrl,
    this.resultUrl,
    this.busy = false,
    this.reported = false,
    this.onReport,
  });

  final String? mannequinUrl;

  /// Rendu de la tenue ; `null` : le mannequin seul est affiché.
  final String? resultUrl;
  final bool busy;

  /// Image déjà signalée par ce client.
  final bool reported;

  /// Ouvre le signalement de l'image générée.
  final VoidCallback? onReport;

  /// Format des rendus (FLUX `3:4`, 1K) et des photos de mannequins.
  static const aspectRatio = 3 / 4;

  @override
  Widget build(BuildContext context) => AspectRatio(
    aspectRatio: aspectRatio,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(AppTheme.radiusLg),
      child: ColoredBox(
        color: AppColors.bgSecondary,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (resultUrl != null)
              InteractiveViewer(
                maxScale: 4,
                child: AppNetworkImage(
                  key: ValueKey(resultUrl),
                  url: resultUrl,
                  fit: BoxFit.contain,
                  semanticLabel: 'Rendu de la tenue sur le mannequin',
                ),
              )
            else
              AppNetworkImage(
                key: ValueKey(mannequinUrl),
                url: mannequinUrl,
                fit: BoxFit.contain,
                placeholderIcon: Icons.accessibility_new,
                semanticLabel: 'Mannequin',
              ),
            if (resultUrl != null && !busy)
              Positioned(
                // Zone tactile de 48 px : pastilles à 12 px du bord.
                top: 0,
                left: 12,
                right: 12,
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    const _AiBadge(),
                    _ReportButton(reported: reported, onTap: onReport),
                  ],
                ),
              ),
            if (busy) const _BusyOverlay(),
          ],
        ),
      ),
    ),
  );
}

class _AiBadge extends StatelessWidget {
  const _AiBadge();

  @override
  Widget build(BuildContext context) => const _Pill(
    icon: Icons.auto_awesome,
    iconColor: AppColors.iconMain,
    label: 'Généré par IA',
  );
}

/// « Signaler » sur l'image générée, puis « Signalé » une fois envoyé.
class _ReportButton extends StatelessWidget {
  const _ReportButton({required this.reported, this.onTap});

  final bool reported;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final pill = SizedBox(
      height: 48,
      child: Center(
        widthFactor: 1,
        child: reported
            ? const _Pill(
                icon: Icons.check,
                iconColor: AppColors.iconSuccess,
                label: 'Signalé',
              )
            : const _Pill(
                icon: Icons.flag_outlined,
                iconColor: AppColors.iconPrimary,
                label: 'Signaler',
              ),
      ),
    );
    if (reported) return pill;
    return Semantics(
      // Nœud à part : sinon le bouton se fond dans la description de l'image.
      container: true,
      button: true,
      label: "Signaler l'image générée par IA",
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: pill,
      ),
    );
  }
}

/// Pastille posée sur l'image.
class _Pill extends StatelessWidget {
  const _Pill({
    required this.icon,
    required this.iconColor,
    required this.label,
  });

  final IconData icon;
  final Color iconColor;
  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.bgSurface,
      borderRadius: BorderRadius.circular(AppTheme.radiusPill),
      border: Border.all(color: AppColors.borderPrimary),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: iconColor),
          const SizedBox(width: 4),
          Text(
            label,
            style: AppTypography.captionMedium.copyWith(
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Voile + messages successifs pendant le rendu (6 à 10 s en moyenne).
class _BusyOverlay extends StatefulWidget {
  const _BusyOverlay();

  static const messages = [
    'Préparation des vêtements…',
    'Habillage du mannequin…',
    'Derniers ajustements…',
  ];

  @override
  State<_BusyOverlay> createState() => _BusyOverlayState();
}

class _BusyOverlayState extends State<_BusyOverlay> {
  var _index = 0;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // Animation purement visuelle (pas d'état métier).
    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (_index < _BusyOverlay.messages.length - 1) {
        setState(() => _index++);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.bgOverlay,
    child: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox.square(
            dimension: 36,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppColors.iconInverse,
              semanticsLabel: 'Rendu en cours',
            ),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            child: Text(
              _BusyOverlay.messages[_index],
              key: ValueKey(_index),
              style: AppTypography.body1Medium.copyWith(
                color: AppColors.textInverse,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
