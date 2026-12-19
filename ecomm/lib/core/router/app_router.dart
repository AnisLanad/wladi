import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/addresses/domain/address_entities.dart';
import '../../features/addresses/presentation/providers/addresses_providers.dart';
import '../../features/addresses/presentation/providers/delivery_selection_provider.dart';
import '../../features/addresses/presentation/screens/address_form_screen.dart';
import '../../features/addresses/presentation/screens/addresses_screen.dart';
import '../../features/addresses/presentation/screens/delivery_screen.dart';
import '../../features/auth/domain/auth_status.dart';
import '../../features/auth/presentation/providers/auth_provider.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/register_screen.dart';
import '../../features/auth/presentation/screens/reset_code_screen.dart';
import '../../features/auth/presentation/screens/reset_password_screen.dart';
import '../../features/auth/presentation/screens/reset_success_screen.dart';
import '../../features/auth/presentation/screens/verify_email_screen.dart';
import '../../features/cart/presentation/screens/cart_screen.dart';
import '../../features/catalog/domain/product_query.dart';
import '../../features/catalog/presentation/screens/brands_screen.dart';
import '../../features/catalog/presentation/screens/category_screen.dart';
import '../../features/catalog/presentation/screens/home_screen.dart';
import '../../features/catalog/presentation/screens/image_search_screen.dart';
import '../../features/catalog/presentation/screens/product_detail_screen.dart';
import '../../features/catalog/presentation/screens/results_screen.dart';
import '../../features/catalog/presentation/catalog_navigation.dart';
import '../../features/catalog/presentation/widgets/catalog_product_card.dart';
import '../../features/cart/presentation/providers/cart_provider.dart';
import '../../features/catalog/presentation/screens/search_screen.dart';
import '../../features/checkout/domain/checkout_entities.dart';
import '../../features/checkout/presentation/providers/checkout_providers.dart';
import '../../features/checkout/presentation/screens/checkout_summary_screen.dart';
import '../../features/checkout/presentation/screens/order_placed_screen.dart';
import '../../features/checkout/presentation/screens/receipt_upload_screen.dart';
import '../../features/checkout/presentation/widgets/payment_methods_section.dart';
import '../../features/favorites/presentation/screens/favorites_screen.dart';
import '../../features/checkout/data/checkout_repository_impl.dart';
import '../../features/checkout/presentation/widgets/cancel_order_sheet.dart';
import '../../features/kids/presentation/screens/children_screen.dart';
import '../../features/kids/presentation/screens/interests_screen.dart';
import '../../features/kids/presentation/screens/setup_steps_screens.dart';
import '../../features/notifications/domain/notification_entities.dart';
import '../../features/notifications/presentation/providers/push_controller.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/orders/domain/order_entities.dart';
import '../../features/orders/presentation/providers/orders_providers.dart';
import '../../features/orders/presentation/screens/my_purchases_screen.dart';
import '../../features/orders/presentation/screens/order_tracking_screen.dart';
import '../../features/catalog/presentation/providers/catalog_providers.dart';
import '../../features/catalog/presentation/providers/search_providers.dart';
import '../../features/favorites/presentation/providers/favorites_provider.dart';
import '../../features/onboarding/presentation/providers/onboarding_provider.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/profile/presentation/providers/profile_providers.dart';
import '../../features/promotions/presentation/screens/offers_screen.dart';
import '../../features/reviews/presentation/screens/product_reviews_screen.dart';
import '../../features/reviews/presentation/screens/write_review_screen.dart';
import '../../features/reviews/presentation/widgets/product_reviews_section.dart';
import '../../features/profile/presentation/screens/change_password_screen.dart';
import '../../features/profile/presentation/screens/contact_screen.dart';
import '../../features/profile/presentation/screens/content_page_screen.dart';
import '../../features/profile/presentation/screens/edit_profile_screen.dart';
import '../../features/profile/presentation/screens/help_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/profile/presentation/screens/settings_screen.dart';
import '../../features/cart/domain/cart_entities.dart';
import '../../features/tryon/domain/tryon_entities.dart';
import '../../features/tryon/presentation/providers/tryon_providers.dart';
import '../../features/tryon/presentation/screens/tryon_screen.dart';
import '../../shared/widgets/app_snackbar.dart';
import '../presentation/splash_screen.dart';
import 'app_routes.dart';
import 'main_shell.dart';

/// Logique de redirection, isolée pour être testable sans widget.
///
/// [onboardingDone] : tant que l'onboarding de première ouverture n'a pas été
/// vu, toute navigation y mène (la destination est conservée dans `from`).
String? resolveRedirect({
  required AuthStatus status,
  required Uri uri,
  bool onboardingDone = true,
}) {
  final location = uri.path;
  final splash = AppRoutes.path(AppRoutes.splash);
  final login = AppRoutes.path(AppRoutes.login);
  final onboarding = AppRoutes.path(AppRoutes.onboarding);

  if (status == AuthStatus.unknown) {
    return location == splash
        ? null
        : '$splash?from=${Uri.encodeComponent(uri.toString())}';
  }

  if (!onboardingDone) {
    if (location == onboarding) return null;
    final from = location == splash
        ? uri.queryParameters['from']
        : uri.toString();
    return from == null || from == AppRoutes.path(AppRoutes.home)
        ? onboarding
        : '$onboarding?from=${Uri.encodeComponent(from)}';
  }
  if (location == onboarding) {
    return uri.queryParameters['from'] ?? AppRoutes.path(AppRoutes.home);
  }

  if (location == splash) {
    final from = uri.queryParameters['from'];
    if (from != null &&
        !(status == AuthStatus.unauthenticated &&
            AppRoutes.isProtected(from))) {
      return from;
    }
    return AppRoutes.path(AppRoutes.home);
  }

  if (status == AuthStatus.unauthenticated && AppRoutes.isProtected(location)) {
    return '$login?from=${Uri.encodeComponent(uri.toString())}';
  }

  if (status == AuthStatus.authenticated && AppRoutes.isAuthRoute(location)) {
    return uri.queryParameters['from'] ?? AppRoutes.path(AppRoutes.home);
  }

  return null;
}

final appRouterProvider = Provider<GoRouter>((ref) {
  // Le routeur est créé une fois ; il réévalue `redirect` à chaque changement
  // de statut via ce Listenable.
  final authListenable = ValueNotifier<AuthStatus>(
    ref.read(authStatusProvider),
  );
  ref.listen<AuthStatus>(
    authStatusProvider,
    (_, next) => authListenable.value = next,
  );
  ref.onDispose(authListenable.dispose);

  final onboardingListenable = ValueNotifier<bool>(
    ref.read(onboardingDoneProvider),
  );
  ref.listen<bool>(
    onboardingDoneProvider,
    (_, next) => onboardingListenable.value = next,
  );
  ref.onDispose(onboardingListenable.dispose);

  final router = GoRouter(
    initialLocation: AppRoutes.path(AppRoutes.home),
    refreshListenable: Listenable.merge([authListenable, onboardingListenable]),
    debugLogDiagnostics: kDebugMode,
    redirect: (context, state) => resolveRedirect(
      status: authListenable.value,
      uri: state.uri,
      onboardingDone: onboardingListenable.value,
    ),
    routes: [
      GoRoute(
        name: AppRoutes.onboarding,
        path: AppRoutes.path(AppRoutes.onboarding),
        builder: (context, state) {
          final from = state.uri.queryParameters['from'];
          return OnboardingScreen(
            onDone: () => context.go(from ?? AppRoutes.path(AppRoutes.home)),
            // « Commencer » : étape 1 du parcours Wladi (création de compte).
            onStart: () => context.goNamed(
              AppRoutes.register,
              queryParameters: AppRoutes.query({'from': from}),
            ),
          );
        },
      ),
      // Parcours d'inscription Wladi (Module 14) : étapes 3 et 4, puis
      // notifications, adresse et « Tout est prêt ». `from` = destination.
      GoRoute(
        name: AppRoutes.setupChildren,
        path: AppRoutes.path(AppRoutes.setupChildren),
        builder: (context, state) {
          void next() => context.goNamed(
            AppRoutes.setupInterests,
            queryParameters: _fromQuery(state),
          );
          return ChildrenScreen(onDone: next, onSkip: next);
        },
      ),
      GoRoute(
        name: AppRoutes.setupInterests,
        path: AppRoutes.path(AppRoutes.setupInterests),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            void next() {
              ref.invalidate(homeFeedProvider);
              context.goNamed(
                AppRoutes.setupNotifications,
                queryParameters: _fromQuery(state),
              );
            }

            return InterestsScreen(onDone: next, onSkip: next);
          },
        ),
      ),
      GoRoute(
        name: AppRoutes.setupNotifications,
        path: AppRoutes.path(AppRoutes.setupNotifications),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => SetupNotificationsScreen(
            onEnable: () => ref.read(pushControllerProvider.notifier).enable(),
            onNext: () => context.goNamed(
              AppRoutes.setupAddress,
              queryParameters: _fromQuery(state),
            ),
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.setupAddress,
        path: AppRoutes.path(AppRoutes.setupAddress),
        builder: (context, state) {
          void next() => context.goNamed(
            AppRoutes.setupDone,
            queryParameters: _fromQuery(state),
          );
          return SetupAddressScreen(
            onAddAddress: () async {
              await context.pushNamed(AppRoutes.addressNew);
              if (context.mounted) next();
            },
            onNext: next,
          );
        },
      ),
      GoRoute(
        name: AppRoutes.setupDone,
        path: AppRoutes.path(AppRoutes.setupDone),
        builder: (context, state) => SetupDoneScreen(
          onFinish: () => context.go(
            state.uri.queryParameters['from'] ?? AppRoutes.path(AppRoutes.home),
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.myChildren,
        path: AppRoutes.path(AppRoutes.myChildren),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => ChildrenScreen(
            setup: false,
            onDone: () {
              ref.invalidate(homeFeedProvider);
              _closeOr(context, AppRoutes.profile);
            },
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.myInterests,
        path: AppRoutes.path(AppRoutes.myInterests),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => InterestsScreen(
            setup: false,
            onDone: () {
              ref.invalidate(homeFeedProvider);
              _closeOr(context, AppRoutes.profile);
            },
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.editProfile,
        path: AppRoutes.path(AppRoutes.editProfile),
        builder: (context, state) => const _EditProfileStep(),
      ),
      GoRoute(
        name: AppRoutes.changePassword,
        path: AppRoutes.path(AppRoutes.changePassword),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => ChangePasswordScreen(
            // Lu une fois : le rafraîchissement du profil après l'envoi ne
            // doit pas faire réapparaître « Mot de passe actuel ».
            hasPassword: ref.read(currentUserProvider)?.hasPassword ?? true,
            onChanged: () {
              ref.read(authProvider.notifier).refreshUser();
              _closeOr(context, AppRoutes.settings);
            },
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.settings,
        path: AppRoutes.path(AppRoutes.settings),
        builder: (context, state) => const _SettingsStep(),
      ),
      GoRoute(
        name: AppRoutes.contact,
        path: AppRoutes.path(AppRoutes.contact),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) {
            final user = ref.watch(currentUserProvider);
            return ContactScreen(
              email: user?.email,
              initialPhone: user?.phone,
              onSent: () => _closeOr(context, AppRoutes.settings),
            );
          },
        ),
      ),
      GoRoute(
        name: AppRoutes.help,
        path: AppRoutes.path(AppRoutes.help),
        builder: (context, state) => HelpScreen(
          onOpenPage: (slug) => openContentPage(context, slug),
          onContact: () => context.pushNamed(AppRoutes.contact),
        ),
      ),
      GoRoute(
        name: AppRoutes.contentPage,
        path: AppRoutes.path(AppRoutes.contentPage),
        builder: (context, state) =>
            ContentPageScreen(slug: state.pathParameters['slug']!),
      ),
      GoRoute(
        name: AppRoutes.splash,
        path: AppRoutes.path(AppRoutes.splash),
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        name: AppRoutes.login,
        path: AppRoutes.path(AppRoutes.login),
        builder: (context, state) =>
            LoginScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      GoRoute(
        name: AppRoutes.register,
        path: AppRoutes.path(AppRoutes.register),
        builder: (context, state) =>
            RegisterScreen(redirectTo: state.uri.queryParameters['from']),
      ),
      GoRoute(
        name: AppRoutes.verifyEmail,
        path: AppRoutes.path(AppRoutes.verifyEmail),
        redirect: (context, state) => _requireQuery(state, ['email']),
        builder: (context, state) =>
            VerifyEmailScreen(email: state.uri.queryParameters['email']!),
      ),
      GoRoute(
        name: AppRoutes.forgotPassword,
        path: AppRoutes.path(AppRoutes.forgotPassword),
        builder: (context, state) => ForgotPasswordScreen(
          initialEmail: state.uri.queryParameters['email'],
        ),
      ),
      GoRoute(
        name: AppRoutes.resetCode,
        path: AppRoutes.path(AppRoutes.resetCode),
        redirect: (context, state) => _requireQuery(state, ['email']),
        builder: (context, state) =>
            ResetCodeScreen(email: state.uri.queryParameters['email']!),
      ),
      GoRoute(
        name: AppRoutes.resetPassword,
        path: AppRoutes.path(AppRoutes.resetPassword),
        redirect: (context, state) => _requireQuery(state, ['email', 'code']),
        builder: (context, state) => ResetPasswordScreen(
          email: state.uri.queryParameters['email']!,
          code: state.uri.queryParameters['code']!,
        ),
      ),
      GoRoute(
        name: AppRoutes.resetSuccess,
        path: AppRoutes.path(AppRoutes.resetSuccess),
        builder: (context, state) => const ResetSuccessScreen(),
      ),
      GoRoute(
        name: AppRoutes.productDetail,
        path: AppRoutes.path(AppRoutes.productDetail),
        builder: (context, state) => ProductDetailScreen(
          slug: state.pathParameters['slug']!,
          reviews: (detail) => ProductReviewsSection(
            productId: detail.summary.id,
            productName: detail.summary.name,
            productImage: detail.images.isEmpty
                ? null
                : detail.images.first.thumbnailUrl ?? detail.images.first.url,
            fallbackAverage: detail.summary.ratingAvg,
            fallbackCount: detail.summary.ratingCount,
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.productReviews,
        path: AppRoutes.path(AppRoutes.productReviews),
        builder: (context, state) => ProductReviewsScreen(
          productId: state.pathParameters['id']!,
          productName: state.uri.queryParameters['name'],
        ),
      ),
      GoRoute(
        name: AppRoutes.writeReview,
        path: AppRoutes.path(AppRoutes.writeReview),
        builder: (context, state) => WriteReviewScreen(
          productId: state.pathParameters['productId']!,
          productName: state.uri.queryParameters['name'],
          productImage: state.uri.queryParameters['image'],
          orderId: state.uri.queryParameters['order'],
          onDone: () => context.canPop()
              ? context.pop(true)
              : context.goNamed(AppRoutes.home),
        ),
      ),
      GoRoute(
        name: AppRoutes.tryOn,
        path: AppRoutes.path(AppRoutes.tryOn),
        builder: (context, state) => const _TryOnRoute(),
      ),
      GoRoute(
        name: AppRoutes.imageSearch,
        path: AppRoutes.path(AppRoutes.imageSearch),
        builder: (context, state) => const ImageSearchScreen(),
      ),
      GoRoute(
        name: AppRoutes.favorites,
        path: AppRoutes.path(AppRoutes.favorites),
        builder: (context, state) => const FavoritesScreen(),
      ),
      GoRoute(
        name: AppRoutes.offers,
        path: AppRoutes.path(AppRoutes.offers),
        builder: (context, state) => OffersScreen(
          productsBuilder: (products) => ProductCarousel(products: products),
          onViewAll: (promotion) => context.openResults(
            ProductQuery(promotion: promotion.id),
            title: promotion.name,
          ),
          onShopNow: () => context.goNamed(AppRoutes.home),
        ),
      ),
      GoRoute(
        name: AppRoutes.notifications,
        path: AppRoutes.path(AppRoutes.notifications),
        builder: (context, state) => NotificationsScreen(
          onOpenTarget: (target) => openNotificationTarget(context, target),
        ),
      ),
      GoRoute(
        name: AppRoutes.addresses,
        path: AppRoutes.path(AppRoutes.addresses),
        builder: (context, state) => AddressesScreen(
          selectMode: state.uri.queryParameters['select'] == '1',
          selectedId: state.uri.queryParameters['selected'],
        ),
      ),
      GoRoute(
        name: AppRoutes.addressNew,
        path: AppRoutes.path(AppRoutes.addressNew),
        builder: (context, state) => const AddressFormScreen(),
      ),
      GoRoute(
        name: AppRoutes.addressEdit,
        path: AppRoutes.path(AppRoutes.addressEdit),
        builder: (context, state) =>
            AddressFormScreen(addressId: state.pathParameters['id']),
      ),
      GoRoute(
        name: AppRoutes.checkoutAddress,
        path: AppRoutes.path(AppRoutes.checkoutAddress),
        builder: (context, state) => _CheckoutAddressStep(
          subtotal: state.uri.queryParameters['subtotal'],
        ),
      ),
      GoRoute(
        name: AppRoutes.checkoutDelivery,
        path: AppRoutes.path(AppRoutes.checkoutDelivery),
        builder: (context, state) => DeliveryScreen(
          subtotal: double.tryParse(
            state.uri.queryParameters['subtotal'] ?? '',
          ),
          paymentSection: const PaymentMethodsSection(),
          onContinue: () => context.pushNamed(AppRoutes.checkoutSummary),
        ),
      ),
      GoRoute(
        name: AppRoutes.checkoutSummary,
        path: AppRoutes.path(AppRoutes.checkoutSummary),
        builder: (context, state) => const _CheckoutSummaryStep(),
      ),
      GoRoute(
        name: AppRoutes.checkoutNewAddress,
        path: AppRoutes.path(AppRoutes.checkoutNewAddress),
        builder: (context, state) => Consumer(
          builder: (context, ref, _) => AddressFormScreen(
            onSaved: (address) {
              ref
                  .read(deliverySelectionProvider.notifier)
                  .selectAddress(address.id);
              _closeOr(context, AppRoutes.checkoutDelivery);
            },
          ),
        ),
      ),
      GoRoute(
        name: AppRoutes.checkoutPlaced,
        path: AppRoutes.path(AppRoutes.checkoutPlaced),
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return OrderPlacedScreen(
            orderId: id,
            onUploadReceipt: () => context.pushNamed(
              AppRoutes.orderReceipt,
              pathParameters: {'id': id},
            ),
            onTrackOrder: () => context.pushNamed(
              AppRoutes.orderTracking,
              pathParameters: {'id': id},
            ),
            onContinueShopping: () => context.goNamed(AppRoutes.home),
          );
        },
      ),
      GoRoute(
        name: AppRoutes.orderReceipt,
        path: AppRoutes.path(AppRoutes.orderReceipt),
        builder: (context, state) =>
            ReceiptUploadScreen(orderId: state.pathParameters['id']!),
      ),
      GoRoute(
        name: AppRoutes.orders,
        path: AppRoutes.path(AppRoutes.orders),
        builder: (context, state) => MyPurchasesScreen(
          onOpenOrder: (id) => context.pushNamed(
            AppRoutes.orderTracking,
            pathParameters: {'id': id},
          ),
          onStartShopping: () => context.goNamed(AppRoutes.home),
        ),
      ),
      GoRoute(
        name: AppRoutes.orderTracking,
        path: AppRoutes.path(AppRoutes.orderTracking),
        builder: (context, state) =>
            _OrderTrackingStep(orderId: state.pathParameters['id']!),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => Consumer(
          builder: (context, ref, _) => MainShell(
            navigationShell: navigationShell,
            cartCount: ref.watch(cartCountProvider),
          ),
        ),
        branches: [
          _tab(AppRoutes.home, const HomeScreen()),
          _tab(
            AppRoutes.category,
            const CategoryScreen(),
            routes: [
              GoRoute(
                name: AppRoutes.brands,
                path: AppRoutes.subPath(AppRoutes.brands),
                builder: (context, state) => const BrandsScreen(),
              ),
            ],
          ),
          _tab(
            AppRoutes.search,
            const SearchScreen(),
            routes: [
              GoRoute(
                name: AppRoutes.searchResults,
                path: AppRoutes.subPath(AppRoutes.searchResults),
                builder: (context, state) {
                  final params = state.uri.queryParameters;
                  return ResultsScreen(
                    // La clé force un nouvel écran quand la requête change.
                    key: ValueKey(state.uri.query),
                    query: ProductQuery.fromQueryParameters(params),
                    title: params['title'],
                  );
                },
              ),
            ],
          ),
          _tab(AppRoutes.cart, const _CartTab()),
          _tab(AppRoutes.profile, const _ProfileTab()),
        ],
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

StatefulShellBranch _tab(
  String name,
  Widget screen, {
  List<RouteBase> routes = const [],
}) => StatefulShellBranch(
  routes: [
    GoRoute(
      name: name,
      path: AppRoutes.path(name),
      builder: (context, state) => screen,
      routes: routes,
    ),
  ],
);

/// Paramètres obligatoires d'un écran du parcours auth : sans eux (lien
/// cassé, redémarrage), retour au début du parcours.
String? _requireQuery(GoRouterState state, List<String> keys) {
  final params = state.uri.queryParameters;
  if (keys.every((k) => params[k]?.isNotEmpty ?? false)) return null;
  return keys.contains('code')
      ? AppRoutes.path(AppRoutes.forgotPassword)
      : AppRoutes.path(AppRoutes.login);
}

// Les onglets reçoivent l'état de session du routeur : les features cart /
// profile n'importent pas la présentation de la feature auth (ni le panier
// celle du catalogue : ses cartes « Vous aimerez aussi » sont injectées).

class _CartTab extends StatelessWidget {
  const _CartTab();

  @override
  Widget build(BuildContext context) => Consumer(
    builder: (context, ref, _) => CartScreen(
      isGuest: ref.watch(authStatusProvider) == AuthStatus.unauthenticated,
      onLogin: () => context.goNamed(
        AppRoutes.login,
        queryParameters: {'from': AppRoutes.path(AppRoutes.cart)},
      ),
      onCheckout: (subtotal) => _startCheckout(context, ref, subtotal),
      productCardBuilder: (product) => CatalogProductCard(product: product),
      onTryOn: ref.watch(tryOnEnabledProvider).valueOrNull ?? false
          ? () => context.pushNamed(AppRoutes.tryOn)
          : null,
    ),
  );
}

/// Essayage virtuel : articles essayables du panier (un par produit), ceux
/// cochés servant de sélection de départ.
class _TryOnRoute extends ConsumerWidget {
  const _TryOnRoute();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartProvider);
    final lines = cart.valueOrNull?.items;
    final candidates = <String, TryOnCandidate>{};
    final preselected = <String>{};
    for (final line in lines ?? const <CartLine>[]) {
      final slot = TryOnSlot.fromCode(line.tryonSlot);
      if (!line.canTryOn || slot == null) continue;
      candidates.putIfAbsent(
        line.productId,
        () => TryOnCandidate(
          productId: line.productId,
          name: line.name,
          slot: slot,
          imageUrl: line.thumbnailUrl,
        ),
      );
      if (line.selected) preselected.add(line.productId);
    }
    return TryOnScreen(
      // Panier en erreur : liste vide (l'écran propose le retour au panier).
      candidates: lines == null && !cart.hasError
          ? null
          : candidates.values.toList(),
      preselected: preselected,
      onBackToCart: () => context.goNamed(AppRoutes.cart),
    );
  }
}

/// « Commander » : étape livraison si le client a déjà une adresse, sinon
/// saisie de l'adresse (Figma 28).
Future<void> _startCheckout(
  BuildContext context,
  WidgetRef ref,
  double subtotal,
) async {
  final query = {'subtotal': subtotal.toStringAsFixed(2)};
  List<Address> addresses;
  try {
    addresses = await ref.read(addressesProvider.future);
  } catch (_) {
    addresses = const [];
  }
  if (!context.mounted) return;
  ref.read(deliverySelectionProvider.notifier).reset();
  ref.read(checkoutProvider.notifier).reset();
  context.pushNamed(
    addresses.isEmpty ? AppRoutes.checkoutAddress : AppRoutes.checkoutDelivery,
    queryParameters: query,
  );
}

/// Étape 1 du parcours : l'adresse enregistrée devient celle de la commande.
class _CheckoutAddressStep extends ConsumerWidget {
  const _CheckoutAddressStep({this.subtotal});

  final String? subtotal;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AddressFormScreen(
    forCheckout: true,
    onSaved: (address) {
      ref.read(deliverySelectionProvider.notifier).selectAddress(address.id);
      context.pushReplacementNamed(
        AppRoutes.checkoutDelivery,
        queryParameters: AppRoutes.query({'subtotal': subtotal}),
      );
    },
  );
}

/// Étape 3 : récapitulatif. La livraison choisie (feature `addresses`) est
/// transmise à la feature `checkout` sous forme de [CheckoutRequest].
class _CheckoutSummaryStep extends ConsumerWidget {
  const _CheckoutSummaryStep();

  Future<void> _changeAddress(
    BuildContext context,
    WidgetRef ref,
    String? current,
  ) async {
    final picked = await context.pushNamed<Address>(
      AppRoutes.addresses,
      queryParameters: AppRoutes.query({'select': '1', 'selected': current}),
    );
    if (picked != null) {
      ref.read(deliverySelectionProvider.notifier).selectAddress(picked.id);
    }
  }

  void _placed(BuildContext context, WidgetRef ref, PlacedOrder order) {
    // Les lignes commandées ont quitté le panier côté serveur.
    ref.read(cartProvider.notifier).refresh();
    ref.read(deliverySelectionProvider.notifier).reset();
    ref.read(checkoutProvider.notifier).reset();
    context.goNamed(AppRoutes.checkoutPlaced, pathParameters: {'id': order.id});
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selection = ref.watch(deliverySelectionProvider);
    final addressId =
        selection.addressId ?? ref.watch(defaultAddressProvider)?.id;
    if (addressId == null) {
      return AddressFormScreen(
        forCheckout: true,
        onSaved: (address) => ref
            .read(deliverySelectionProvider.notifier)
            .selectAddress(address.id),
      );
    }
    return CheckoutSummaryScreen(
      request: CheckoutRequest(
        addressId: addressId,
        mode: selection.mode,
        stopdeskId: selection.stopdeskId,
        stopdeskName: selection.stopdeskName,
      ),
      onChangeAddress: () => _changeAddress(context, ref, addressId),
      onAddAddress: () => context.pushNamed(AppRoutes.checkoutNewAddress),
      onEditItems: () => context.goNamed(AppRoutes.cart),
      onChangePayment: () => context.canPop()
          ? context.pop()
          : context.pushNamed(AppRoutes.checkoutDelivery),
      onPlaced: (order) => _placed(context, ref, order),
    );
  }
}

/// Deep-link d'une notification (écran Notifications, push touché).
void openNotificationTarget(BuildContext context, NotificationTarget target) {
  switch (target) {
    case OrderTarget(:final orderId):
      context.pushNamed(
        AppRoutes.orderTracking,
        pathParameters: {'id': orderId},
      );
    case ProductTarget(:final slug):
      context.pushNamed(
        AppRoutes.productDetail,
        pathParameters: {'slug': slug},
      );
    case CategoryTarget():
      context.goNamed(AppRoutes.category);
    case HomeTarget():
      context.goNamed(AppRoutes.home);
    case OffersTarget():
      context.pushNamed(AppRoutes.offers);
  }
}

/// Même deep-link sans `BuildContext` (notification touchée hors écran).
void openNotificationTargetWith(GoRouter router, NotificationTarget target) {
  switch (target) {
    case OrderTarget(:final orderId):
      router.pushNamed(
        AppRoutes.orderTracking,
        pathParameters: {'id': orderId},
      );
    case ProductTarget(:final slug):
      router.pushNamed(AppRoutes.productDetail, pathParameters: {'slug': slug});
    case CategoryTarget():
      router.goNamed(AppRoutes.category);
    case HomeTarget():
      router.goNamed(AppRoutes.home);
    case OffersTarget():
      router.pushNamed(AppRoutes.offers);
  }
}

/// Ouvre une page de contenu administrable (CGU, confidentialité...).
void openContentPage(BuildContext context, String slug) =>
    context.pushNamed(AppRoutes.contentPage, pathParameters: {'slug': slug});

/// Onglet Profil (Figma 34) : les compteurs panier / favoris viennent de
/// l'état local des features cart / favorites.
class _ProfileTab extends ConsumerWidget {
  const _ProfileTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) => ProfileScreen(
    user: ref.watch(currentUserProvider),
    cartCount: ref.watch(cartCountProvider),
    favoritesCount: ref.watch(favoriteIdsProvider)?.length,
    onRefresh: () => ref.read(authProvider.notifier).refreshUser(),
    onEditProfile: () => context.pushNamed(AppRoutes.editProfile),
    onOpenFavorites: () => context.pushNamed(AppRoutes.favorites),
    onOpenPurchases: () async {
      await context.pushNamed(AppRoutes.orders);
      ref.invalidate(profileSummaryProvider);
    },
    onOpenOffers: () => context.pushNamed(AppRoutes.offers),
    onOpenNotifications: () => context.pushNamed(AppRoutes.notifications),
    onOpenSettings: () => context.pushNamed(AppRoutes.settings),
    onOpenChildren: () => context.pushNamed(AppRoutes.myChildren),
    onOpenInterests: () => context.pushNamed(AppRoutes.myInterests),
  );
}

/// Ferme l'écran courant. Ouvert directement par son URL (web : lien, page
/// rechargée), il n'a rien à dépiler : on rejoint alors la route [fallback].
/// Conserve la destination finale `from` d'une étape à l'autre.
Map<String, String> _fromQuery(GoRouterState state) =>
    AppRoutes.query({'from': state.uri.queryParameters['from']});

void _closeOr(BuildContext context, String fallback) =>
    context.canPop() ? context.pop() : context.goNamed(fallback);

class _EditProfileStep extends ConsumerWidget {
  const _EditProfileStep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    if (user == null) return const SplashScreen();
    return EditProfileScreen(
      user: user,
      onUserChanged: ref.read(authProvider.notifier).updateUser,
      onSaved: () => _closeOr(context, AppRoutes.profile),
    );
  }
}

/// Paramètres : la déconnexion et la suppression du compte purgent aussi
/// les données locales liées au compte (historique de recherche).
class _SettingsStep extends ConsumerWidget {
  const _SettingsStep();

  Future<void> _leave(
    BuildContext context,
    WidgetRef ref,
    Future<void> Function() endSession, {
    String? message,
    bool accountDeleted = false,
  }) async {
    await ref.read(searchHistoryProvider.notifier).clear();
    // Avant la révocation de la session : l'appareil ne reçoit plus de push.
    // Compte supprimé : la session est déjà révoquée, on n'appelle plus l'API.
    await ref
        .read(pushControllerProvider.notifier)
        .unregister(remote: !accountDeleted);
    await endSession();
    if (!context.mounted) return;
    context.goNamed(AppRoutes.home);
    if (message != null) showAppSnackBar(context, message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.read(authProvider.notifier);
    return SettingsScreen(
      hasPassword: ref.watch(currentUserProvider)?.hasPassword ?? true,
      onChangePassword: () => context.pushNamed(AppRoutes.changePassword),
      onOpenAddresses: () => context.pushNamed(AppRoutes.addresses),
      onOpenHelp: () => context.pushNamed(AppRoutes.help),
      onContact: () => context.pushNamed(AppRoutes.contact),
      onOpenPage: (slug) => openContentPage(context, slug),
      onSignOut: () => _leave(context, ref, auth.signOut),
      onAccountDeleted: () => _leave(
        context,
        ref,
        auth.endSession,
        message: 'Votre compte a été supprimé.',
        accountDeleted: true,
      ),
    );
  }
}

/// Suivi d'une commande (Figma 32) : la pop-up d'annulation (feature
/// `checkout`) et l'envoi du reçu sont injectés dans la feature `orders`.
class _OrderTrackingStep extends ConsumerWidget {
  const _OrderTrackingStep({required this.orderId});

  final String orderId;

  Future<bool> _cancel(BuildContext context, WidgetRef ref) async {
    try {
      final placed = await ref.read(checkoutRepositoryProvider).order(orderId);
      if (!context.mounted) return false;
      final cancelled = await showCancelOrderSheet(context, placed);
      if (cancelled == null) return false;
      // Les onglets « En cours » / « Annulées » changent.
      for (final tab in OrdersTab.values) {
        ref.invalidate(ordersListProvider(tab));
      }
      return true;
    } catch (_) {
      if (context.mounted) {
        showAppSnackBar(context, 'Impossible d’annuler la commande.');
      }
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => OrderTrackingScreen(
    orderId: orderId,
    onCancel: (_) => _cancel(context, ref),
    onUploadReceipt: () async {
      await context.pushNamed(
        AppRoutes.orderReceipt,
        pathParameters: {'id': orderId},
      );
      ref.invalidate(orderDetailProvider(orderId));
    },
    onReordered: () {
      ref.read(cartProvider.notifier).refresh();
      context.goNamed(AppRoutes.cart);
    },
    // Avis produits (feature `reviews`, Module 11).
    onWriteReview: (line) async {
      await context.pushNamed(
        AppRoutes.writeReview,
        pathParameters: {'productId': line.productId!},
        queryParameters: AppRoutes.query({
          'name': line.name,
          'image': line.image,
          'order': orderId,
        }),
      );
      ref.invalidate(orderDetailProvider(orderId));
    },
  );
}
