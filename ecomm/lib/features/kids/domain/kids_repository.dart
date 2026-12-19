import 'kids_entities.dart';

/// Profils enfants et centres d'intérêt de l'utilisateur connecté.
abstract interface class KidsRepository {
  Future<List<Interest>> interests();

  Future<List<Child>> children();

  /// Remplace toute la liste (étape 3 de l'onboarding, écran « Mes enfants »).
  Future<List<Child>> saveChildren(List<Child> children);

  Future<Set<String>> myInterests();

  Future<Set<String>> saveInterests(Set<String> slugs);
}
