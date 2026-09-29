/// Noms et chemins des routes, centralisés.
///
/// Naviguer avec `context.goNamed(AppRoutes.cart)` — jamais `Navigator.push`.
abstract final class AppRoutes {
  static const splash = 'splash';
  static const login = 'login';

  // Parcours d'authentification (Module 1).
  static const register = 'register';
  static const verifyEmail = 'verify-email';
  static const forgotPassword = 'forgot-password';
  static const resetCode = 'reset-code';
  static const resetPassword = 'reset-password';
  static const resetSuccess = 'reset-success';

  // Onglets de la bottom nav (ordre des maquettes).
  static const home = 'home';
  static const category = 'category';
  static const search = 'search';
  static const cart = 'cart';
  static const profile = 'profile';

  // Catalogue (Module 3) — accessibles en invité.
  /// Sous-route de l'onglet Recherche ; paramètres = `ProductQuery` + `title`.
  static const searchResults = 'search-results';

  /// Sous-route de l'onglet Catégories.
  static const brands = 'brands';

  /// Plein écran (hors bottom nav), paramètre `:slug`.
  static const productDetail = 'product';

  /// Favoris (Module 4) — plein écran, accessible depuis l'en-tête.
  static const favorites = 'favorites';

  /// Écran d'attente du Module 10.
  static const notifications = 'notifications';

  static const paths = <String, String>{
    splash: '/splash',
    login: '/login',
    register: '/register',
    verifyEmail: '/verify-email',
    forgotPassword: '/forgot-password',
    resetCode: '/forgot-password/code',
    resetPassword: '/forgot-password/new-password',
    resetSuccess: '/forgot-password/success',
    home: '/',
    category: '/category',
    search: '/search',
    cart: '/cart',
    profile: '/profile',
    searchResults: '/search/results',
    brands: '/category/brands',
    productDetail: '/product/:slug',
    favorites: '/favorites',
    notifications: '/notifications',
  };

  /// Segment relatif d'une sous-route (`/search/results` → `results`).
  static String subPath(String name) => path(name).split('/').last;

  static String path(String name) => paths[name]!;

  /// Préfixes de chemins nécessitant une session (compte, commandes, ...).
  /// Le catalogue, la recherche et le panier restent accessibles en invité.
  static const protectedPrefixes = <String>{'/profile'};

  static bool isProtected(String location) => protectedPrefixes.any(
    (prefix) => location == prefix || location.startsWith('$prefix/'),
  );

  /// Écrans réservés aux visiteurs non connectés (connexion, inscription,
  /// vérification, mot de passe oublié).
  static bool isAuthRoute(String location) =>
      location == paths[login] ||
      location == paths[register] ||
      location == paths[verifyEmail] ||
      location == paths[forgotPassword] ||
      location.startsWith('${paths[forgotPassword]}/');

  /// Paramètres de requête sans les valeurs nulles / vides.
  static Map<String, String> query(Map<String, String?> params) => {
    for (final entry in params.entries)
      if (entry.value != null && entry.value!.isNotEmpty)
        entry.key: entry.value!,
  };
}
