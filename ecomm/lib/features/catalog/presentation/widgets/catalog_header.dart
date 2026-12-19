import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_logo.dart';
import '../../../../shared/widgets/badged_icon.dart';

/// En-tête Accueil / Catégories : dégradé bleu clair, cœur (favoris),
/// logo, cloche (notifications) puis barre de recherche.
class CatalogHeader extends StatelessWidget {
  const CatalogHeader({
    super.key,
    required this.onFavorites,
    required this.onNotifications,
    required this.onSearch,
    this.onImageSearch,
    this.unreadNotifications = 0,
  });

  final VoidCallback onFavorites;
  final VoidCallback onNotifications;
  final VoidCallback onSearch;

  /// Recherche par image (Module 16) ; `null` masque l'icône appareil photo
  /// (fonction désactivée par l'administrateur).
  final VoidCallback? onImageSearch;

  /// Pastille de la cloche (notifications non lues, Module 10).
  final int unreadNotifications;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [AppColors.buttonTertiaryBgPressed, AppColors.bgSurface],
      ),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
        child: Column(
          children: [
            Row(
              children: [
                IconButton(
                  tooltip: 'Favoris',
                  onPressed: onFavorites,
                  icon: const Icon(Icons.favorite_border),
                  color: AppColors.iconPrimary,
                ),
                const Expanded(child: Center(child: AppLogo())),
                IconButton(
                  tooltip: unreadNotifications > 0
                      ? 'Notifications ($unreadNotifications non lues)'
                      : 'Notifications',
                  onPressed: onNotifications,
                  icon: BadgedIcon(
                    icon: Icons.notifications_none_rounded,
                    count: unreadNotifications,
                  ),
                  color: AppColors.iconPrimary,
                ),
              ],
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: CatalogSearchBar(
                onTap: onSearch,
                onImageSearch: onImageSearch,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

/// Barre de recherche des maquettes : caméra | texte | loupe.
///
/// En lecture seule si [controller] est null (un tap ouvre la recherche),
/// éditable sinon. L'icône appareil photo n'apparaît que si
/// [onImageSearch] est fourni.
class CatalogSearchBar extends StatelessWidget {
  const CatalogSearchBar({
    super.key,
    this.onTap,
    this.onImageSearch,
    this.controller,
    this.focusNode,
    this.hint = 'Rechercher un produit…',
    this.autofocus = false,
    this.onChanged,
    this.onSubmitted,
    this.onClear,
  });

  final VoidCallback? onTap;
  final VoidCallback? onImageSearch;
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final String hint;
  final bool autofocus;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final hintStyle = AppTypography.body1.copyWith(
      color: AppColors.inputPlaceholder,
    );
    final Widget field = controller == null
        ? Text(hint, style: hintStyle, maxLines: 1)
        : TextField(
            controller: controller,
            focusNode: focusNode,
            autofocus: autofocus,
            onChanged: onChanged,
            onSubmitted: onSubmitted,
            textInputAction: TextInputAction.search,
            style: AppTypography.body1,
            cursorColor: AppColors.inputBorderFocus,
            decoration: InputDecoration.collapsed(
              hintText: hint,
              hintStyle: hintStyle,
            ),
          );

    return Material(
      color: AppColors.inputBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusPill),
        side: const BorderSide(color: AppColors.inputBorder),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: SizedBox(
          height: 44,
          child: Row(
            children: [
              if (onImageSearch != null) ...[
                IconButton(
                  tooltip: 'Recherche par image',
                  onPressed: onImageSearch,
                  icon: const Icon(Icons.photo_camera_outlined, size: 20),
                  color: AppColors.iconSecondary,
                ),
                Container(
                  width: 1,
                  height: 18,
                  color: AppColors.borderSecondary,
                ),
                const SizedBox(width: 8),
              ] else
                const SizedBox(width: 16),
              Expanded(child: field),
              if (onClear != null)
                IconButton(
                  tooltip: 'Effacer',
                  onPressed: onClear,
                  icon: const Icon(Icons.close, size: 18),
                  color: AppColors.iconSecondary,
                )
              else
                IconButton(
                  tooltip: 'Rechercher',
                  onPressed: controller == null
                      ? onTap
                      : () => onSubmitted?.call(controller!.text),
                  icon: const Icon(Icons.search, size: 20),
                  color: AppColors.iconSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Titre de section + « Voir tout ».
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.onViewAll});

  final String title;
  final VoidCallback? onViewAll;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 20, 8, 8),
    child: Row(
      children: [
        Expanded(child: Text(title, style: AppTypography.header3)),
        if (onViewAll != null)
          TextButton(
            onPressed: onViewAll,
            style: TextButton.styleFrom(
              foregroundColor: AppColors.buttonTertiaryText,
              textStyle: AppTypography.body2Medium,
              visualDensity: VisualDensity.compact,
            ),
            child: const Text('Voir tout'),
          ),
      ],
    ),
  );
}

/// Bandeau texte promotionnel (fond de marque).
class PromoStripBanner extends StatelessWidget {
  const PromoStripBanner({super.key, required this.text, this.onTap});

  final String text;

  /// Lien administrable du bandeau (`offers`, `category:<slug>`...).
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.bgMain,
    child: InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: AppTypography.body2Medium.copyWith(
            color: AppColors.textInverse,
          ),
        ),
      ),
    ),
  );
}
