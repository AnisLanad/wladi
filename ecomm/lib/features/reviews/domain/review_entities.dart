import 'package:freezed_annotation/freezed_annotation.dart';

part 'review_entities.freezed.dart';

/// État de modération d'un avis (seuls les avis approuvés sont publics).
enum ReviewStatus {
  pending('pending', 'En attente de validation'),
  approved('approved', 'Publié'),
  rejected('rejected', 'Refusé');

  const ReviewStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  static ReviewStatus? fromApi(String? value) {
    for (final status in values) {
      if (status.apiValue == value) return status;
    }
    return null;
  }
}

/// Tri de la liste « Tous les avis » (`?sort=`).
enum ReviewSort {
  newest('newest', 'Plus récents'),
  oldest('oldest', 'Plus anciens'),
  ratingDesc('rating_desc', 'Meilleures notes'),
  ratingAsc('rating_asc', 'Moins bonnes notes');

  const ReviewSort(this.apiValue, this.label);

  final String apiValue;
  final String label;
}

/// Avis client (carte « Amira K. · 12 déc. 2024 · ★★★★☆ »).
@freezed
abstract class Review with _$Review {
  const factory Review({
    required int id,
    required int rating,
    @Default('') String title,
    @Default('') String comment,
    @Default([]) List<String> images,
    required String authorName,
    @Default(false) bool verifiedPurchase,
    @Default(false) bool isMine,
    required DateTime createdAt,

    /// Renseignés uniquement pour l'avis du client connecté.
    ReviewStatus? status,
    @Default('') String rejectionReason,
  }) = _Review;
}

/// Moyenne et répartition des notes approuvées.
@freezed
abstract class RatingSummary with _$RatingSummary {
  const factory RatingSummary({
    @Default(0) double average,
    @Default(0) int count,

    /// Nombre d'avis par note (clés 1 à 5).
    @Default({}) Map<int, int> distribution,
  }) = _RatingSummary;

  const RatingSummary._();

  int countFor(int stars) => distribution[stars] ?? 0;

  /// Part (0–1) des avis ayant [stars] étoiles.
  double shareOf(int stars) => count == 0 ? 0 : countFor(stars) / count;
}

/// Page de `GET /api/products/<id>/reviews`.
@freezed
abstract class ReviewPage with _$ReviewPage {
  const factory ReviewPage({
    @Default([]) List<Review> items,
    @Default(1) int page,
    @Default(0) int total,
    @Default(RatingSummary()) RatingSummary summary,

    /// Avis du client connecté (quel que soit son statut).
    Review? mine,
    @Default(false) bool canReview,
  }) = _ReviewPage;

  const ReviewPage._();

  bool get hasMore => items.length < total;
}

/// Filtres de la liste des avis d'un produit.
@freezed
abstract class ReviewQuery with _$ReviewQuery {
  const factory ReviewQuery({
    required String productId,
    @Default(ReviewSort.newest) ReviewSort sort,

    /// Note exacte (1–5) ; `null` = toutes.
    int? rating,
    @Default(false) bool withPhotos,
  }) = _ReviewQuery;
}

/// Photo jointe à un avis (octets lus depuis la galerie / l'appareil photo).
class ReviewPhoto {
  const ReviewPhoto({required this.bytes, required this.filename});

  final List<int> bytes;
  final String filename;
}

/// Saisie de l'écran « Rédiger un avis ».
@freezed
abstract class ReviewDraft with _$ReviewDraft {
  const factory ReviewDraft({
    required int rating,
    @Default('') String title,
    @Default('') String comment,

    /// Commande livrée d'origine (facultative : l'API prend la dernière).
    String? orderId,

    /// Nouvelles photos ; en modification, remplacent les existantes.
    @Default([]) List<ReviewPhoto> photos,

    /// Modification : retirer les photos existantes sans en ajouter.
    @Default(false) bool removePhotos,
  }) = _ReviewDraft;
}
