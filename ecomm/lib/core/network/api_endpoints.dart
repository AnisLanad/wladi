/// Chemins de l'API Django, relatifs à `AppConfig.apiBaseUrl`.
abstract final class ApiEndpoints {
  static const health = '/api/health';

  // auth (Module 1)
  static const authRegister = '/api/auth/register';
  static const authLogin = '/api/auth/login';
  static const authGoogle = '/api/auth/google';
  static const authRefresh = '/api/auth/refresh';
  static const authLogout = '/api/auth/logout';
  static const authVerifyEmail = '/api/auth/verify-email';
  static const authResendCode = '/api/auth/resend-code';
  static const authForgotPassword = '/api/auth/forgot-password';
  static const authCheckResetCode = '/api/auth/check-reset-code';
  static const authResetPassword = '/api/auth/reset-password';
  static const authMe = '/api/auth/me';

  // catalogue (Module 3) — routes publiques, accessibles en invité
  static const home = '/api/home';
  static const categories = '/api/categories';
  static const brands = '/api/brands';
  static const products = '/api/products';
  static const productFilters = '/api/products/filters';
  static const search = '/api/search';

  /// Recherche par image (Module 16) : config publique, recherche (connecté).
  static const imageSearch = '/api/search/image';
  static const imageSearchConfig = '/api/search/image/config';

  static String product(String slug) =>
      '/api/products/${Uri.encodeComponent(slug)}';

  // favoris (Module 4) — nécessitent une session
  static const favorites = '/api/favorites';
  static const favoriteIds = '/api/favorites/ids';
  static const favoritesMerge = '/api/favorites/merge';

  static String favorite(String productId) =>
      '/api/favorites/${Uri.encodeComponent(productId)}';

  // panier (Module 5) — `preview` et `recommendations` sont publiques
  static const cart = '/api/cart';
  static const cartItems = '/api/cart/items';
  static const cartMerge = '/api/cart/merge';
  static const cartPreview = '/api/cart/preview';
  static const cartRecommendations = '/api/cart/recommendations';

  static String cartItem(String itemId) =>
      '/api/cart/items/${Uri.encodeComponent(itemId)}';

  // adresses (Module 6) — nécessitent une session
  static const addresses = '/api/addresses';

  static String address(String id) =>
      '/api/addresses/${Uri.encodeComponent(id)}';

  static String addressDefault(String id) => '${address(id)}/default';

  // référentiel et livraison (Module 6) — routes publiques
  static const geoWilayas = '/api/geo/wilayas';
  static const geoCommunes = '/api/geo/communes';
  static const shippingQuote = '/api/shipping/quote';
  static const shippingInfo = '/api/shipping/info';
  static const shippingStopdesks = '/api/shipping/stopdesks';

  // commandes et paiement (Module 7) — session requise sauf moyens de paiement
  static const paymentMethods = '/api/payment-methods';
  static const orders = '/api/orders';
  static const ordersPreview = '/api/orders/preview';

  static String order(String id) => '/api/orders/${Uri.encodeComponent(id)}';

  static String orderCancel(String id) => '${order(id)}/cancel';

  static String orderReceipt(String id) => '${order(id)}/receipt';

  static String orderReorder(String id) => '${order(id)}/reorder';

  // profil et paramètres (Module 9) — session requise
  static const usersMe = '/api/users/me';
  static const usersMeAvatar = '/api/users/me/avatar';
  static const usersMeChangePassword = '/api/users/me/change-password';
  static const usersMePreferences = '/api/users/me/preferences';
  static const usersMeSummary = '/api/users/me/summary';

  // contenus et support (Module 9) — routes publiques
  static const contentPages = '/api/content';
  static const supportContact = '/api/support/contact';

  static String contentPage(String slug) =>
      '/api/content/${Uri.encodeComponent(slug)}';

  // notifications (Module 10) — session requise
  static const devices = '/api/devices';
  static const notifications = '/api/notifications';
  static const notificationsReadAll = '/api/notifications/read-all';
  static const notificationsUnreadCount = '/api/notifications/unread-count';

  static String device(String token) =>
      '/api/devices/${Uri.encodeComponent(token)}';

  static String notificationRead(int id) => '/api/notifications/$id/read';

  // avis produits (Module 11) — lecture publique, écriture avec session
  static String productReviews(String productId) =>
      '/api/products/${Uri.encodeComponent(productId)}/reviews';

  static String review(int id) => '/api/reviews/$id';

  // Promotions (Module 12).
  static const promotions = '/api/promotions';

  // Enfants et centres d'intérêt (Module 14).
  static const interests = '/api/interests';
  static const children = '/api/children';
  static const usersMeInterests = '/api/users/me/interests';

  static String child(String id) => '/api/children/${Uri.encodeComponent(id)}';

  // Essayage virtuel IA (Module 15) — `config` publique, le reste avec session.
  static const tryonConfig = '/api/tryon/config';
  static const tryon = '/api/tryon';

  static String tryonResult(String id) =>
      '/api/tryon/${Uri.encodeComponent(id)}';

  static String tryonReport(String id) => '${tryonResult(id)}/report';

  /// Routes appelées sans Bearer ni tentative de refresh.
  static const publicAuthPaths = {
    authRegister,
    authLogin,
    authGoogle,
    authRefresh,
    authLogout,
    authVerifyEmail,
    authResendCode,
    authForgotPassword,
    authCheckResetCode,
    authResetPassword,
  };
}
