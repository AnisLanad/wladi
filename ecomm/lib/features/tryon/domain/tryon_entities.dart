import 'package:freezed_annotation/freezed_annotation.dart';

part 'tryon_entities.freezed.dart';

/// Type de pièce d'un article essayable (codes de l'API, Module 15).
enum TryOnSlot {
  top('top', 'Haut'),
  bottom('bottom', 'Bas'),
  fullBody('full_body', 'Tenue complète'),
  outerwear('outerwear', 'Veste / manteau'),
  shoes('shoes', 'Chaussures');

  const TryOnSlot(this.code, this.label);

  final String code;
  final String label;

  static TryOnSlot? fromCode(String? code) {
    for (final value in values) {
      if (value.code == code) return value;
    }
    return null;
  }

  /// Deux pièces qui ne se portent pas ensemble : même type, ou tenue
  /// complète (robe, pyjama...) avec un haut ou un bas. Même règle que
  /// `resolve_items` côté API (`TRYON_SLOT_CONFLICT`).
  bool conflictsWith(TryOnSlot other) {
    if (this == other) return true;
    const separates = {TryOnSlot.top, TryOnSlot.bottom};
    return (this == fullBody && separates.contains(other)) ||
        (other == fullBody && separates.contains(this));
  }
}

/// Article du panier proposé pour l'essayage (une entrée par produit).
@freezed
abstract class TryOnCandidate with _$TryOnCandidate {
  const factory TryOnCandidate({
    required String productId,
    required String name,
    required TryOnSlot slot,
    String? imageUrl,
  }) = _TryOnCandidate;
}

/// Mannequin vitrine d'une tranche d'âge (`0-2`, `3-5`, `6-9`, `10-13`,
/// `14-18`).
@freezed
abstract class TryOnMannequin with _$TryOnMannequin {
  const factory TryOnMannequin({
    required String ageRange,
    required String label,
    String? imageUrl,
  }) = _TryOnMannequin;
}

/// Essais du jour du client (les rendus déjà en cache ne sont pas décomptés).
@freezed
abstract class TryOnQuota with _$TryOnQuota {
  const factory TryOnQuota({
    required int limit,
    required int used,
    required int remaining,
    DateTime? resetsAt,
  }) = _TryOnQuota;
}

/// `GET /api/tryon/config`.
@freezed
abstract class TryOnConfig with _$TryOnConfig {
  const factory TryOnConfig({
    required bool enabled,
    @Default(4) int maxItems,
    @Default([]) List<TryOnMannequin> mannequins,
    @Default('6-9') String defaultMannequin,

    /// `null` pour un invité.
    TryOnQuota? quota,
  }) = _TryOnConfig;

  const TryOnConfig._();

  TryOnMannequin? mannequin(String? ageRange) {
    for (final m in mannequins) {
      if (m.ageRange == ageRange) return m;
    }
    return null;
  }
}

enum TryOnStatus {
  pending,
  processing,
  succeeded,
  failed;

  static TryOnStatus fromApi(String? value) => switch (value) {
    'processing' => TryOnStatus.processing,
    'succeeded' => TryOnStatus.succeeded,
    'failed' => TryOnStatus.failed,
    _ => TryOnStatus.pending,
  };

  bool get isFinal => this == succeeded || this == failed;
}

/// Motif de signalement d'une image générée (codes de l'API).
enum TryOnReportReason {
  inappropriate('inappropriate', 'Elle est choquante ou inappropriée'),
  distorted('distorted', 'Elle est déformée ou ratée'),
  inaccurate('inaccurate', 'Elle ne ressemble pas aux articles'),
  other('other', 'Autre problème');

  const TryOnReportReason(this.code, this.label);

  final String code;
  final String label;
}

/// Rendu d'une tenue sur un mannequin (`POST /api/tryon`,
/// `GET /api/tryon/<id>`).
@freezed
abstract class TryOnResult with _$TryOnResult {
  const factory TryOnResult({
    required String id,
    required TryOnStatus status,
    String? imageUrl,
    required String mannequin,
    @Default([]) List<String> productIds,
    String? errorCode,
    String? errorMessage,

    /// Signalé par ce client, en attente de traitement.
    @Default(false) bool reported,

    /// Renvoyé par `POST /api/tryon` uniquement.
    TryOnQuota? quota,
  }) = _TryOnResult;
}
