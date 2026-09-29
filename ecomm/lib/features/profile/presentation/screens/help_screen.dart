import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/profile_entities.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_menu.dart';

/// Aide : pages publiées depuis le back-office (FAQ, à propos, CGU...) et
/// « Nous contacter ».
class HelpScreen extends ConsumerWidget {
  const HelpScreen({super.key, required this.onOpenPage, this.onContact});

  final ValueChanged<String> onOpenPage;
  final VoidCallback? onContact;

  static IconData _icon(String slug) => switch (slug) {
    ContentSlugs.faq => Icons.help_outline,
    ContentSlugs.about => Icons.storefront_outlined,
    ContentSlugs.returnRefundPolicy => Icons.assignment_return_outlined,
    ContentSlugs.safetyPrivacy ||
    ContentSlugs.privacyPolicy => Icons.privacy_tip_outlined,
    ContentSlugs.legalNotice => Icons.gavel_outlined,
    _ => Icons.description_outlined,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pages = ref.watch(contentPagesProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Aide')),
      body: pages.when(
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(contentPagesProvider),
        ),
        data: (pages) => ListView(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 32),
          children: [
            if (pages.isNotEmpty)
              ProfileMenuCard(
                title: 'Informations',
                items: [
                  for (final page in pages)
                    ProfileMenuItem(
                      key: Key('help-page-${page.slug}'),
                      icon: _icon(page.slug),
                      label: page.title,
                      onTap: () => onOpenPage(page.slug),
                    ),
                ],
              ),
            const SizedBox(height: 24),
            ProfileMenuCard(
              title: 'Besoin d’aide ?',
              items: [
                ProfileMenuItem(
                  key: const Key('help-contact'),
                  icon: Icons.chat_bubble_outline,
                  label: 'Nous contacter',
                  subtitle: 'Réponse par email sous 48 h',
                  onTap: onContact,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
