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

  /// Carnet d'adresses (Module 6) — plein écran, session requise.
  /// `?select=1&selected=<id>` : mode sélection (renvoie l'adresse choisie).
  static const addresses = 'addresses';
  static const addressNew = 'address-new';

  /// Paramètre `:id`.
  static const addressEdit = 'address-edit';

  /// Parcours de commande : adresse (Figma 28) → livraison (Figma 29).
  /// Paramètre de requête `subtotal` (articles cochés du panier).
  static const checkoutAddress = 'checkout-address';
  static const checkoutDelivery = 'checkout-delivery';

  /// Récapitulatif (Figma 30), nouvelle adresse depuis le récapitulatif,
  /// « Commande passée » (Figma 31, paramètre `:id`) — Module 7.
  static const checkoutSummary = 'checkout-summary';
  static const checkoutNewAddress = 'checkout-new-address';
  static const checkoutPlaced = 'checkout-placed';

  /// Envoi du reçu de paiement d'une commande, paramètre `:id`.
  static const orderReceipt = 'order-receipt';

  /// « Mes achats » et suivi d'une commande (Figma 32, paramètre `:id`) —
  /// Module 8.
  static const orders = 'orders';
  static const orderTracking = 'order-tracking';

  /// Boîte de réception des notifications (Module 10) — session requise.
  static const notifications = 'notifications';

  /// « Tous les avis » d'un produit (public ; `?name=`) et « Rédiger un
  /// avis » (session requise ; `?name=&image=&order=`), Module 11.
  static const productReviews = 'product-reviews';
  static const writeReview = 'write-review';

  /// Onboarding de première ouverture (Module 9) — `?from=` : destination.
  static const onboarding = 'onboarding';

  /// Profil et paramètres (Module 9) — session requise.
  static const editProfile = 'edit-profile';
  static const changePassword = 'change-password';
  static const settings = 'settings';
  static const contact = 'contact';

  /// Aide et pages de contenu (CGU, FAQ...) — accessibles en invité ;
  /// paramètre `:slug` (`ContentSlugs`).
  /// Offres : promotions en cours et codes promo publics (Module 12) —
  /// accessible en invité.
  static const offers = 'offers';

  /// Suite du parcours d'inscription Wladi (Module 14), session requise ;
  /// `?from=` : destination finale. Étapes 3 (enfants) et 4 (centres
  /// d'intérêt), puis notifications, adresse de livraison et « Tout est prêt ».
  static const setupChildren = 'setup-children';
  static const setupInterests = 'setup-interests';
  static const setupNotifications = 'setup-notifications';
  static const setupAddress = 'setup-address';
  static const setupDone = 'setup-done';

  /// « Mes enfants » et « Centres d'intérêt » depuis le profil.
  static const myChildren = 'my-children';
  static const myInterests = 'my-interests';

  /// Essayage virtuel IA des articles du panier (Module 15) — plein écran,
  /// session requise ; les articles viennent du panier (composé par le
  /// routeur).
  static const tryOn = 'try-on';

  /// Recherche par image (icône appareil photo de la barre de recherche,
  /// Module 16) — plein écran, session requise.
  static const imageSearch = 'image-search';

  static const help = 'help';
  static const contentPage = 'content-page';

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
    offers: '/offers',
    notifications: '/notifications',
    productReviews: '/product-reviews/:id',
    writeReview: '/reviews/write/:productId',
    addresses: '/addresses',
    addressNew: '/addresses/new',
    addressEdit: '/addresses/:id/edit',
    checkoutAddress: '/checkout/address',
    checkoutDelivery: '/checkout/delivery',
    checkoutSummary: '/checkout/summary',
    checkoutNewAddress: '/checkout/address/new',
    checkoutPlaced: '/checkout/placed/:id',
    orderReceipt: '/orders/:id/receipt',
    orders: '/orders',
    orderTracking: '/orders/:id',
    onboarding: '/onboarding',
    editProfile: '/profile/edit',
    changePassword: '/profile/password',
    settings: '/profile/settings',
    contact: '/contact',
    setupChildren: '/setup/children',
    setupInterests: '/setup/interests',
    setupNotifications: '/setup/notifications',
    setupAddress: '/setup/address',
    setupDone: '/setup/done',
    myChildren: '/profile/children',
    myInterests: '/profile/interests',
    tryOn: '/try-on',
    imageSearch: '/image-search',
    help: '/help',
    contentPage: '/pages/:slug',
  };

  /// Segment relatif d'une sous-route (`/search/results` → `results`).
  static String subPath(String name) => path(name).split('/').last;

  static String path(String name) => paths[name]!;

  /// Préfixes de chemins nécessitant une session (compte, commandes, ...).
  /// Le catalogue, la recherche et le panier restent accessibles en invité.
  static const protectedPrefixes = <String>{
    '/profile',
    '/addresses',
    '/checkout',
    '/orders',
    '/contact',
    '/notifications',
    '/reviews',
    '/setup',
    '/try-on',
    '/image-search',
  };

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

  /// Première étape après la vérification de l'email (enfants), qui
  /// conserve la destination finale [from].
  static String setupStart(String? from) {
    final start = path(setupChildren);
    return from == null || from.isEmpty
        ? start
        : '$start?from=${Uri.encodeComponent(from)}';
  }

  /// Paramètres de requête sans les valeurs nulles / vides.
  static Map<String, String> query(Map<String, String?> params) => {
    for (final entry in params.entries)
      if (entry.value != null && entry.value!.isNotEmpty)
        entry.key: entry.value!,
  };
}
