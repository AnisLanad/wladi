import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/empty_state.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/selectable_chip.dart';
import '../../domain/review_entities.dart';
import '../providers/reviews_providers.dart';
import '../widgets/rating_breakdown.dart';
import '../widgets/review_card.dart';

/// « Tous les avis » d'un produit : répartition des notes, filtre par note /
/// avec photos, tri, pagination (écran hors maquette, « Feedback section »
/// à venir dans le Figma).
class ProductReviewsScreen extends ConsumerWidget {
  const ProductReviewsScreen({
    super.key,
    required this.productId,
    this.productName,
  });

  final String productId;
  final String? productName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(reviewFiltersProvider(productId));
    final filters = ref.read(reviewFiltersProvider(productId).notifier);
    final async = ref.watch(reviewsListProvider(query));
    return Scaffold(
      appBar: AppBar(
        title: const Text('Avis clients'),
        actions: [
          PopupMenuButton<ReviewSort>(
            key: const Key('reviews-sort'),
            tooltip: 'Trier',
            icon: const Icon(Icons.sort_rounded),
            initialValue: query.sort,
            onSelected: (sort) => filters.state = query.copyWith(sort: sort),
            itemBuilder: (context) => [
              for (final sort in ReviewSort.values)
                PopupMenuItem(value: sort, child: Text(sort.label)),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        color: AppColors.loader,
        onRefresh: () =>
            ref.read(reviewsListProvider(query).notifier).refresh(),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: _Header(
                productName: productName,
                query: query,
                summary: async.valueOrNull?.page.summary,
                onChanged: (next) => filters.state = next,
              ),
            ),
            ...async.when(
              skipLoadingOnReload: true,
              loading: () => const [
                SliverFillRemaining(hasScrollBody: false, child: Loader()),
              ],
              error: (error, _) => [
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState.fromError(
                    error,
                    onRetry: () => ref.invalidate(reviewsListProvider(query)),
                  ),
                ),
              ],
              data: (state) => state.items.isEmpty
                  ? [
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: EmptyState(
                          icon: Icons.rate_review_outlined,
                          title: query.rating == null && !query.withPhotos
                              ? 'Aucun avis pour le moment'
                              : 'Aucun avis pour ce filtre',
                        ),
                      ),
                    ]
                  : [_ReviewsList(query: query, state: state)],
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.productName,
    required this.query,
    required this.summary,
    required this.onChanged,
  });

  final String? productName;
  final ReviewQuery query;
  final RatingSummary? summary;
  final ValueChanged<ReviewQuery> onChanged;

  void _toggleRating(int stars) => onChanged(
    query.rating == stars
        ? query.copyWith(rating: null)
        : query.copyWith(rating: stars),
  );

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 16,
      children: [
        if (productName != null && productName!.isNotEmpty)
          Text(
            productName!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body1Medium.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        if (summary != null)
          RatingBreakdown(
            summary: summary!,
            selected: query.rating,
            onSelect: _toggleRating,
          ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            spacing: 8,
            children: [
              SelectableChip(
                label: 'Tous',
                selected: query.rating == null && !query.withPhotos,
                onTap: () =>
                    onChanged(query.copyWith(rating: null, withPhotos: false)),
              ),
              for (var stars = 5; stars >= 1; stars--)
                SelectableChip(
                  label: '$stars ★',
                  selected: query.rating == stars,
                  onTap: () => _toggleRating(stars),
                ),
              SelectableChip(
                label: 'Avec photos',
                selected: query.withPhotos,
                onTap: () =>
                    onChanged(query.copyWith(withPhotos: !query.withPhotos)),
              ),
            ],
          ),
        ),
        Text(
          query.sort.label,
          style: AppTypography.caption.copyWith(color: AppColors.textTertiary),
        ),
      ],
    ),
  );
}

class _ReviewsList extends ConsumerWidget {
  const _ReviewsList({required this.query, required this.state});

  final ReviewQuery query;
  final ReviewsListState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(reviewsListProvider(query).notifier);
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      sliver: SliverList.separated(
        itemCount: state.items.length + 1,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          if (index == state.items.length) return _footer(notifier);
          // Pas de relance automatique après une erreur : « Réessayer » manuel.
          if (state.hasMore &&
              state.loadMoreError == null &&
              !state.isLoadingMore &&
              index >= state.items.length - 3) {
            WidgetsBinding.instance.addPostFrameCallback(
              (_) => notifier.loadMore(),
            );
          }
          final review = state.items[index];
          return ReviewCard(
            key: ValueKey('review-${review.id}'),
            review: review,
          );
        },
      ),
    );
  }

  Widget _footer(ReviewsListNotifier notifier) {
    if (state.isLoadingMore) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Loader(size: 24),
      );
    }
    if (state.loadMoreError != null) {
      return Column(
        children: [
          Text(state.loadMoreError!.message, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          AppButton.secondary(
            label: 'Réessayer',
            icon: Icons.refresh,
            expand: false,
            size: AppButtonSize.small,
            onPressed: notifier.loadMore,
          ),
        ],
      );
    }
    return const SizedBox.shrink();
  }
}
