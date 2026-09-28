import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Image distante mise en cache, avec fond neutre pendant le chargement et
/// icône de repli si l'URL est absente ou en erreur.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholderIcon = Icons.image_outlined,
    this.semanticLabel,
  });

  final String? url;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData placeholderIcon;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fallback = _Placeholder(icon: placeholderIcon);
    final Widget image = (url == null || url!.isEmpty)
        ? fallback
        : CachedNetworkImage(
            imageUrl: url!,
            fit: fit,
            placeholder: (_, _) => const _Placeholder(),
            errorWidget: (_, _, _) => fallback,
            fadeInDuration: const Duration(milliseconds: 150),
          );
    final labelled = semanticLabel == null
        ? image
        : Semantics(label: semanticLabel, image: true, child: image);
    return borderRadius == null
        ? labelled
        : ClipRRect(borderRadius: borderRadius!, child: labelled);
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder({this.icon});

  final IconData? icon;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: AppColors.bgSecondary,
    child: icon == null
        ? const SizedBox.expand()
        : Center(child: Icon(icon, color: AppColors.iconTertiary, size: 28)),
  );
}
