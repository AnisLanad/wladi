import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/media/photo_picker.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/photo_source_sheet.dart';
import '../../../../shared/widgets/skeleton.dart';
import '../../domain/catalog_entities.dart';
import '../../domain/image_search.dart';
import '../../domain/product_query.dart';
import '../catalog_navigation.dart';
import '../providers/image_search_providers.dart';
import '../widgets/catalog_product_card.dart';

/// Recherche par image (icône appareil photo de la barre de recherche) :
/// photo prise ou choisie → articles ressemblants du catalogue.
class ImageSearchScreen extends ConsumerWidget {
  const ImageSearchScreen({super.key});

  static const title = 'Recherche par image';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(imageSearchControllerProvider);
    final config = ref.watch(imageSearchConfigProvider).valueOrNull;
    final controller = ref.read(imageSearchControllerProvider.notifier);
    final quota = state.quota ?? config?.quota;
    final disabled =
        config != null &&
        !config.enabled &&
        state.phase == ImageSearchPhase.idle;

    void textSearch() => context.goNamed(AppRoutes.search);

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        centerTitle: true,
        title: const Text(title),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
      ),
      body: disabled
          ? EmptyState(
              icon: Icons.no_photography_outlined,
              title: 'Recherche par image indisponible',
              message:
                  'Cette fonction est momentanément désactivée. '
                  'Recherchez vos articles par texte.',
              actionLabel: 'Rechercher par texte',
              onAction: textSearch,
            )
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: state.photo == null
                      ? _Intro(
                          quota: quota,
                          busy: state.isBusy,
                          onPick: controller.pickAndSearch,
                        )
                      : _PhotoHeader(
                          photo: state.photo!,
                          quota: quota,
                          busy: state.isBusy,
                          onPick: controller.pickAndSearch,
                        ),
                ),
                ..._results(context, state, controller, textSearch),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 24 + MediaQuery.paddingOf(context).bottom,
                  ),
                ),
              ],
            ),
    );
  }

  List<Widget> _results(
    BuildContext context,
    ImageSearchState state,
    ImageSearchController controller,
    VoidCallback textSearch,
  ) {
    switch (state.phase) {
      case ImageSearchPhase.idle:
        return const [];
      case ImageSearchPhase.searching:
        return [
          const _SectionTitle('Recherche des articles ressemblants…'),
          _grid(itemCount: 4, builder: (_) => const ProductCardSkeleton()),
        ];
      case ImageSearchPhase.failed:
        if (state.canRetry) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: ErrorState(
                message: state.errorMessage ?? '',
                onRetry: controller.retry,
              ),
            ),
          ];
        }
        return [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: AppAlert.error(
                title: _failureTitle(state.errorCode),
                message: state.errorMessage ?? '',
              ),
            ),
          ),
        ];
      case ImageSearchPhase.done:
        final result = state.result!;
        if (result.isEmpty) {
          return [
            SliverFillRemaining(
              hasScrollBody: false,
              child: EmptyState(
                icon: Icons.image_search_rounded,
                title: 'Aucun article ressemblant',
                message:
                    'Essayez une photo nette et bien éclairée, centrée sur '
                    'un seul article, ou recherchez par texte.',
                actionLabel: 'Rechercher par texte',
                onAction: textSearch,
              ),
            ),
          ];
        }
        final products = result.products;
        return [
          if (result.match == ImageSearchMatch.approximate)
            const SliverPadding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverToBoxAdapter(
                child: AppAlert.warning(
                  title: 'Aucun article identique',
                  message:
                      'Voici les articles les plus proches de votre photo.',
                ),
              ),
            ),
          _SectionTitle(
            result.match == ImageSearchMatch.approximate
                ? 'Articles les plus proches'
                : 'Articles ressemblants',
            count: products.length,
          ),
          _grid(
            itemCount: products.length,
            builder: (index) => CatalogProductCard(product: products[index]),
          ),
          if (result.category case final Category category)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
              sliver: SliverToBoxAdapter(
                child: AppButton.secondary(
                  label: 'Voir plus dans ${category.name}',
                  trailingIcon: Icons.arrow_forward,
                  onPressed: () => context.openResults(
                    ProductQuery(category: category.slug),
                    title: category.name,
                  ),
                ),
              ),
            ),
        ];
    }
  }

  static String _failureTitle(String? code) => switch (code) {
    ImageSearchController.accessDeniedCode => 'Accès refusé',
    ImageSearchController.invalidPhotoCode => 'Photo non prise en charge',
    ImageSearchController.quotaExceededCode => 'Limite du jour atteinte',
    _ => 'Recherche impossible',
  };

  static Widget _grid({
    required int itemCount,
    required Widget Function(int index) builder,
  }) => SliverPadding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    sliver: SliverLayoutBuilder(
      builder: (context, constraints) => SliverGrid.builder(
        gridDelegate: productGridDelegate(
          constraints.crossAxisExtent,
          horizontalPadding: 0,
        ),
        itemCount: itemCount,
        itemBuilder: (_, index) => builder(index),
      ),
    ),
  );
}

/// Accueil : explication, deux boutons (appareil photo / galerie), note de
/// confidentialité et quota du jour.
class _Intro extends StatelessWidget {
  const _Intro({required this.quota, required this.busy, required this.onPick});

  final ImageSearchQuota? quota;
  final bool busy;
  final ValueChanged<PhotoSource> onPick;

  @override
  Widget build(BuildContext context) {
    final exhausted = quota != null && quota!.remaining <= 0;
    final enabled = !busy && !exhausted;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 8),
      child: Column(
        children: [
          Container(
            width: 88,
            height: 88,
            decoration: const BoxDecoration(
              color: AppColors.bgMainSubtle,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.photo_camera_outlined,
              size: 40,
              color: AppColors.iconMain,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Trouvez un article en photo',
            style: AppTypography.header3,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            'Photographiez un vêtement, un jouet ou une fourniture : '
            'nous vous montrons les articles qui lui ressemblent.',
            style: AppTypography.body1.copyWith(color: AppColors.textSecondary),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          AppButton(
            label: 'Prendre une photo',
            icon: Icons.photo_camera_outlined,
            onPressed: enabled ? () => onPick(PhotoSource.camera) : null,
          ),
          const SizedBox(height: 12),
          AppButton.secondary(
            label: 'Choisir dans la galerie',
            icon: Icons.photo_library_outlined,
            onPressed: enabled ? () => onPick(PhotoSource.gallery) : null,
          ),
          const SizedBox(height: 16),
          if (quota != null) ...[
            _QuotaText(quota: quota!),
            const SizedBox(height: 4),
          ],
          Text(
            'Votre photo sert uniquement à cette recherche : '
            'elle n’est pas conservée.',
            style: AppTypography.body2.copyWith(color: AppColors.textTertiary),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

/// Aperçu de la photo envoyée + « Changer de photo ».
class _PhotoHeader extends StatelessWidget {
  const _PhotoHeader({
    required this.photo,
    required this.quota,
    required this.busy,
    required this.onPick,
  });

  static const thumbSize = 72.0;

  final PickedPhoto photo;
  final ImageSearchQuota? quota;
  final bool busy;
  final ValueChanged<PhotoSource> onPick;

  Future<void> _change(BuildContext context) async {
    final source = await showPhotoSourceSheet(context);
    if (source != null) onPick(source);
  }

  @override
  Widget build(BuildContext context) {
    final exhausted = quota != null && quota!.remaining <= 0;
    final pixels = (thumbSize * MediaQuery.devicePixelRatioOf(context)).round();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMd),
            child: Image.memory(
              photo.bytes,
              key: ValueKey(photo),
              width: thumbSize,
              height: thumbSize,
              fit: BoxFit.cover,
              cacheWidth: pixels,
              gaplessPlayback: true,
              semanticLabel: 'Votre photo',
              // Aperçu illisible (format exotique) : simple case, la
              // recherche se fait quand même côté serveur.
              errorBuilder: (_, _, _) => const SizedBox.square(
                dimension: thumbSize,
                child: ColoredBox(
                  color: AppColors.bgSecondary,
                  child: Icon(
                    Icons.image_outlined,
                    color: AppColors.iconSecondary,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Votre photo', style: AppTypography.body1Bold),
                if (quota != null) ...[
                  const SizedBox(height: 2),
                  _QuotaText(quota: quota!, align: TextAlign.start),
                ],
              ],
            ),
          ),
          AppButton.tertiary(
            label: 'Changer',
            icon: Icons.photo_camera_outlined,
            onPressed: busy || exhausted ? null : () => _change(context),
          ),
        ],
      ),
    );
  }
}

class _QuotaText extends StatelessWidget {
  const _QuotaText({required this.quota, this.align = TextAlign.center});

  final ImageSearchQuota quota;
  final TextAlign align;

  @override
  Widget build(BuildContext context) {
    final remaining = quota.remaining;
    final text = switch (remaining) {
      <= 0 => 'Limite du jour atteinte : revenez demain.',
      1 => 'Encore 1 recherche aujourd’hui.',
      _ => 'Encore $remaining recherches aujourd’hui.',
    };
    return Text(
      text,
      textAlign: align,
      style: AppTypography.body2.copyWith(
        color: remaining <= 0 ? AppColors.textError : AppColors.textSecondary,
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text, {this.count});

  final String text;
  final int? count;

  @override
  Widget build(BuildContext context) => SliverPadding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
    sliver: SliverToBoxAdapter(
      child: Row(
        children: [
          Expanded(child: Text(text, style: AppTypography.header3)),
          if (count != null)
            Text(
              count == 1 ? '1 article' : '$count articles',
              style: AppTypography.body2.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
        ],
      ),
    ),
  );
}
