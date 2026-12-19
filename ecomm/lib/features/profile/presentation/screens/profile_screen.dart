import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/domain/user.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_avatar.dart';
import '../widgets/profile_menu.dart';

/// Onglet « Profil » (Figma 34) : carte identité (avatar, nom, téléphone)
/// avec 3 compteurs Orders / Cart / Favourites, puis le menu Edit profile,
/// Favourites, My purchases, Notifications, Settings. Déconnexion et
/// adresses sont dans les paramètres.
///
/// L'utilisateur et les compteurs panier / favoris (état local à jour) sont
/// fournis par le routeur ; le nombre de commandes vient de l'API.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({
    super.key,
    required this.user,
    this.cartCount,
    this.favoritesCount,
    this.onRefresh,
    this.onEditProfile,
    this.onOpenFavorites,
    this.onOpenPurchases,
    this.onOpenOffers,
    this.onOpenNotifications,
    this.onOpenSettings,
    this.onOpenChildren,
    this.onOpenInterests,
  });

  /// `null` tant que `/api/auth/me` n'a pas répondu.
  final User? user;
  final int? cartCount;
  final int? favoritesCount;

  /// Rechargement de l'utilisateur (pull-to-refresh).
  final Future<void> Function()? onRefresh;
  final VoidCallback? onEditProfile;
  final VoidCallback? onOpenFavorites;
  final VoidCallback? onOpenPurchases;

  /// Écran « Offres » (Module 12, entrée hors maquette).
  final VoidCallback? onOpenOffers;
  final VoidCallback? onOpenNotifications;
  final VoidCallback? onOpenSettings;

  /// « Mes enfants » et « Centres d'intérêt » (Module 14).
  final VoidCallback? onOpenChildren;
  final VoidCallback? onOpenInterests;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summary = ref.watch(profileSummaryProvider).valueOrNull;
    return Scaffold(
      appBar: AppBar(title: const Text('Profil')),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(profileSummaryProvider);
          await Future.wait<void>([
            if (onRefresh != null) onRefresh!(),
            ref
                .read(profileSummaryProvider.future)
                .then<void>((_) {}, onError: (_) {}),
          ]);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 24, 12, 24),
          children: [
            _IdentityCard(
              user: user,
              orders: summary?.orders,
              cart: cartCount ?? summary?.cart,
              favorites: favoritesCount ?? summary?.favorites,
            ),
            const SizedBox(height: 24),
            ProfileMenuCard(
              items: [
                ProfileMenuItem(
                  key: const Key('profile-edit'),
                  icon: Icons.person_outline,
                  label: 'Modifier le profil',
                  onTap: onEditProfile,
                ),
                if (onOpenChildren != null)
                  ProfileMenuItem(
                    key: const Key('profile-children'),
                    icon: Icons.child_care_outlined,
                    label: 'Mes enfants',
                    onTap: onOpenChildren,
                  ),
                if (onOpenInterests != null)
                  ProfileMenuItem(
                    key: const Key('profile-interests'),
                    icon: Icons.interests_outlined,
                    label: 'Centres d’intérêt',
                    onTap: onOpenInterests,
                  ),
                ProfileMenuItem(
                  key: const Key('profile-favorites'),
                  icon: Icons.sell_outlined,
                  label: 'Favoris',
                  onTap: onOpenFavorites,
                ),
                ProfileMenuItem(
                  key: const Key('profile-purchases'),
                  icon: Icons.menu_book_outlined,
                  label: 'Mes achats',
                  onTap: onOpenPurchases,
                ),
                ProfileMenuItem(
                  key: const Key('profile-offers'),
                  icon: Icons.local_offer_outlined,
                  label: 'Offres et codes promo',
                  onTap: onOpenOffers,
                ),
                ProfileMenuItem(
                  key: const Key('profile-notifications'),
                  icon: Icons.notifications_none,
                  label: 'Notifications',
                  onTap: onOpenNotifications,
                ),
                ProfileMenuItem(
                  key: const Key('profile-settings'),
                  icon: Icons.settings_outlined,
                  label: 'Paramètres',
                  onTap: onOpenSettings,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _IdentityCard extends StatelessWidget {
  const _IdentityCard({
    required this.user,
    required this.orders,
    required this.cart,
    required this.favorites,
  });

  final User? user;
  final int? orders;
  final int? cart;
  final int? favorites;

  @override
  Widget build(BuildContext context) {
    final name = user?.fullName.isNotEmpty ?? false
        ? user!.fullName
        : (user?.email ?? '');
    final contact = user?.phone?.isNotEmpty ?? false
        ? user!.phone!
        : (user?.email ?? '');
    return Container(
      decoration: BoxDecoration(
        color: AppColors.bgPrimary,
        border: Border.all(color: AppColors.borderPrimary),
        borderRadius: BorderRadius.circular(AppTheme.radiusSm),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                ProfileAvatar(name: name, url: user?.avatarUrl),
                const SizedBox(width: 24),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.header2.copyWith(
                          color: AppColors.textPrimary,
                          fontWeight: AppTypography.regular,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        contact,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body1.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.borderPrimary),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _Counter(label: 'Commandes', value: orders),
                const VerticalDivider(width: 1, color: AppColors.borderPrimary),
                _Counter(label: 'Panier', value: cart),
                const VerticalDivider(width: 1, color: AppColors.borderPrimary),
                _Counter(label: 'Favoris', value: favorites),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.label, required this.value});

  final String label;
  final int? value;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      label: '$label : ${value ?? '-'}',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              label,
              style: AppTypography.body1.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            Text(
              value?.toString() ?? '–',
              textAlign: TextAlign.end,
              style: AppTypography.header1.copyWith(
                color: AppColors.textPrimary,
                fontWeight: AppTypography.bold,
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
