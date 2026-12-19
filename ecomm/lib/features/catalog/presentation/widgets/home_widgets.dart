import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../domain/catalog_entities.dart';

/// Onglets de l'accueil (All / Women's / Men's ...), soulignés en bleu.
class HomeTabs extends StatelessWidget {
  const HomeTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelected,
  });

  final List<HomeTab> tabs;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 40,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: tabs.length,
      separatorBuilder: (_, _) => const SizedBox(width: 20),
      itemBuilder: (context, index) {
        final tab = tabs[index];
        final isSelected = tab.slug == selected;
        return Semantics(
          selected: isSelected,
          button: true,
          child: InkWell(
            onTap: () => onSelected(tab.slug),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected
                        ? AppColors.borderAccent
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tab.name,
                style: AppTypography.body1Medium.copyWith(
                  color: isSelected
                      ? AppColors.textAccent
                      : AppColors.textPrimary,
                ),
              ),
            ),
          ),
        );
      },
    ),
  );
}

/// Carrousel de bannières avec indicateurs de page.
class BannerCarousel extends StatefulWidget {
  const BannerCarousel({super.key, required this.banners, this.onTap});

  final List<HomeBanner> banners;
  final ValueChanged<HomeBanner>? onTap;

  @override
  State<BannerCarousel> createState() => _BannerCarouselState();
}

class _BannerCarouselState extends State<BannerCarousel> {
  final _controller = PageController();

  // Page affichée : état purement visuel.
  int _page = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: AspectRatio(
      aspectRatio: 2.1,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppTheme.radiusMd),
        child: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _controller,
              itemCount: widget.banners.length,
              onPageChanged: (page) => setState(() => _page = page),
              itemBuilder: (context, index) => _slide(widget.banners[index]),
            ),
            if (widget.banners.length > 1)
              Positioned(
                bottom: 10,
                left: 0,
                right: 0,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < widget.banners.length; i++)
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.symmetric(horizontal: 3),
                        width: i == _page ? 16 : 6,
                        height: 6,
                        decoration: BoxDecoration(
                          color: i == _page
                              ? AppColors.bgSurface
                              : AppColors.textLight,
                          borderRadius: BorderRadius.circular(
                            AppTheme.radiusPill,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );

  Widget _slide(HomeBanner banner) => GestureDetector(
    onTap: widget.onTap == null ? null : () => widget.onTap!(banner),
    child: Stack(
      fit: StackFit.expand,
      children: [
        AppNetworkImage(url: banner.imageUrl, semanticLabel: banner.title),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.bgOverlay, Colors.transparent],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 96, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (banner.title.isNotEmpty)
                Text(
                  banner.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.header2.copyWith(
                    color: AppColors.textInverse,
                  ),
                ),
              if (banner.subtitle.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  banner.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.body2.copyWith(
                    color: AppColors.textInverse,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    ),
  );
}

/// Catégorie en pastille ronde (grille « Categories » de l'accueil).
class CategoryBubble extends StatelessWidget {
  const CategoryBubble({super.key, required this.category, this.onTap});

  final Category category;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
    child: Column(
      children: [
        SizedBox.square(
          dimension: 56,
          child: ClipOval(
            child: AppNetworkImage(
              url: category.imageUrl,
              placeholderIcon: Icons.category_outlined,
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          category.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.caption,
        ),
      ],
    ),
  );
}

/// Tuile image + libellé (sous-catégories, marques).
class CategoryTile extends StatelessWidget {
  const CategoryTile({
    super.key,
    required this.label,
    this.imageUrl,
    this.onTap,
    this.placeholderIcon = Icons.category_outlined,
  });

  final String label;
  final String? imageUrl;
  final VoidCallback? onTap;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
    child: Column(
      children: [
        AspectRatio(
          aspectRatio: 0.9,
          child: AppNetworkImage(
            url: imageUrl,
            placeholderIcon: placeholderIcon,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
          style: AppTypography.body2,
        ),
      ],
    ),
  );
}
