import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../providers/profile_providers.dart';

/// Page de contenu administrable (`GET /api/content/<slug>`) : CGU,
/// confidentialité, retours, FAQ... Le corps est du texte brut (paragraphes
/// séparés par une ligne vide).
class ContentPageScreen extends ConsumerWidget {
  const ContentPageScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final page = ref.watch(contentPageProvider(slug));
    return Scaffold(
      appBar: AppBar(title: Text(page.valueOrNull?.title ?? '')),
      body: page.when(
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(contentPageProvider(slug)),
        ),
        data: (page) => SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(
                page.title,
                style: AppTypography.header2.copyWith(
                  color: AppColors.textPrimary,
                ),
              ),
              if (page.updatedAt != null) ...[
                const SizedBox(height: 4),
                Text(
                  'Mis à jour le ${Formatters.date(page.updatedAt!)}',
                  style: AppTypography.body2.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              SelectableText(
                page.body.trim(),
                style: AppTypography.body1.copyWith(
                  color: AppColors.textPrimary,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
