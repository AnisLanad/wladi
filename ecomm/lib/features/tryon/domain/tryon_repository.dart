import 'tryon_entities.dart';

/// Essayage virtuel IA (Module 15).
abstract interface class TryOnRepository {
  /// Réglages publics ; le quota n'est renvoyé qu'avec une session.
  Future<TryOnConfig> config();

  /// Demande le rendu de [productIds] sur le mannequin [mannequin] : rendu
  /// immédiat si la tenue est déjà en cache, sinon `pending` (à suivre avec
  /// [result]).
  Future<TryOnResult> create({
    required List<String> productIds,
    required String mannequin,
  });

  Future<TryOnResult> result(String id);

  /// Signale à l'équipe Wladi l'image générée du rendu [id].
  Future<void> report(
    String id, {
    required TryOnReportReason reason,
    String comment = '',
  });
}
