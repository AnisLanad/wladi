import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../domain/catalog_entities.dart';

/// Galerie du détail : image principale paginée + bande de miniatures.
class ProductGallery extends StatefulWidget {
  const ProductGallery({
    super.key,
    required this.images,
    required this.productName,
    required this.overlay,
  });

  final List<ProductImage> images;
  final String productName;

  /// Boutons superposés (retour, partage, favori).
  final List<Widget> overlay;

  @override
  State<ProductGallery> createState() => _ProductGalleryState();
}

class _ProductGalleryState extends State<ProductGallery> {
  final _controller = PageController();

  // Image affichée : état purement visuel.
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) => _controller.animateToPage(
    index,
    duration: const Duration(milliseconds: 250),
    curve: Curves.easeOut,
  );

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    return Column(
      children: [
        AspectRatio(
          aspectRatio: 0.95,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (images.isEmpty)
                AppNetworkImage(url: null, semanticLabel: widget.productName)
              else
                PageView.builder(
                  controller: _controller,
                  itemCount: images.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) => AppNetworkImage(
                    url: images[i].url,
                    semanticLabel: '${widget.productName}, image ${i + 1}',
                  ),
                ),
              ...widget.overlay,
            ],
          ),
        ),
        if (images.length > 1)
          SizedBox(
            height: 76,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              itemCount: images.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, i) => GestureDetector(
                onTap: () => _goTo(i),
                child: Container(
                  width: 64,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    border: Border.all(
                      color: i == _index
                          ? AppColors.borderMain
                          : AppColors.borderPrimary,
                      width: i == _index ? 2 : 1,
                    ),
                  ),
                  child: AppNetworkImage(
                    url: images[i].thumbnailUrl ?? images[i].url,
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm - 2),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Bouton rond blanc superposé à l'image.
class OverlayIconButton extends StatelessWidget {
  const OverlayIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.color = AppColors.iconPrimary,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.bgSurface,
    shape: const CircleBorder(),
    elevation: 1,
    child: IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon, size: 20, color: color),
    ),
  );
}

/// Badge de disponibilité : Disponible / Rupture / Précommande.
class StockBadge extends StatelessWidget {
  const StockBadge({super.key, required this.status, this.leadTimeDays});

  final StockStatus status;
  final int? leadTimeDays;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      StockStatus.inStock => ('Disponible', AppColors.textSuccess),
      StockStatus.outOfStock => ('Rupture de stock', AppColors.textError),
      StockStatus.backorder => (
        leadTimeDays == null
            ? 'Précommande, délai à confirmer'
            : 'Précommande, délai $leadTimeDays j',
        AppColors.alertWarningText,
      ),
    };
    return Text(label, style: AppTypography.body2Medium.copyWith(color: color));
  }
}

/// Tableau « Détails » (libellé | valeur).
class DetailsTable extends StatelessWidget {
  const DetailsTable({super.key, required this.rows});

  final List<({String label, String value})> rows;

  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      border: Border.all(color: AppColors.borderPrimary),
      borderRadius: BorderRadius.circular(AppTheme.radiusSm),
    ),
    child: Column(
      children: [
        for (var i = 0; i < rows.length; i++)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              border: i == 0
                  ? null
                  : const Border(top: BorderSide(color: AppColors.divider)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 110,
                  child: Text(
                    rows[i].label,
                    style: AppTypography.body2.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                Expanded(
                  child: Text(rows[i].value, style: AppTypography.body2Medium),
                ),
              ],
            ),
          ),
      ],
    ),
  );
}

/// Section repliable (Détails, Retours, Sécurité).
class DetailAccordion extends StatelessWidget {
  const DetailAccordion({
    super.key,
    required this.title,
    required this.child,
    this.initiallyExpanded = false,
  });

  final String title;
  final Widget child;
  final bool initiallyExpanded;

  @override
  Widget build(BuildContext context) => ExpansionTile(
    initiallyExpanded: initiallyExpanded,
    tilePadding: const EdgeInsets.symmetric(horizontal: 16),
    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
    expandedAlignment: Alignment.centerLeft,
    iconColor: AppColors.iconPrimary,
    collapsedIconColor: AppColors.iconPrimary,
    shape: const Border(),
    collapsedShape: const Border(),
    title: Text(title, style: AppTypography.body1Medium),
    children: [child],
  );
}
