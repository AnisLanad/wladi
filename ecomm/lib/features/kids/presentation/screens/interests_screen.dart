import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/kids_entities.dart';
import '../providers/kids_providers.dart';
import '../widgets/setup_scaffold.dart';
import '../widgets/tag_chip.dart';

/// « Qu'est-ce qui leur plaît ? » (étape 4 sur 4, Figma 173:6990) : choix
/// libre de centres d'intérêt, utilisés pour personnaliser l'accueil.
///
/// [setup] faux : écran « Centres d'intérêt » du profil.
class InterestsScreen extends ConsumerWidget {
  const InterestsScreen({
    super.key,
    required this.onDone,
    this.onSkip,
    this.setup = true,
  });

  final VoidCallback onDone;
  final VoidCallback? onSkip;
  final bool setup;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final catalog = ref.watch(interestsCatalogProvider);
    final mine = ref.watch(myInterestsProvider);
    if (catalog.isLoading || mine.isLoading) {
      return const Scaffold(body: Loader());
    }
    if (catalog.hasError) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          message: SetupScaffold.errorMessage(catalog.error!),
          onRetry: () => ref.invalidate(interestsCatalogProvider),
        ),
      );
    }
    return _InterestsForm(
      interests: catalog.requireValue,
      initial: mine.value ?? const {},
      setup: setup,
      onDone: onDone,
      onSkip: onSkip,
    );
  }
}

class _InterestsForm extends ConsumerStatefulWidget {
  const _InterestsForm({
    required this.interests,
    required this.initial,
    required this.setup,
    required this.onDone,
    this.onSkip,
  });

  final List<Interest> interests;
  final Set<String> initial;
  final bool setup;
  final VoidCallback onDone;
  final VoidCallback? onSkip;

  @override
  ConsumerState<_InterestsForm> createState() => _InterestsFormState();
}

class _InterestsFormState extends ConsumerState<_InterestsForm> {
  late final Set<String> _selected = {...widget.initial};

  void _toggle(String slug) => setState(
    () =>
        _selected.contains(slug) ? _selected.remove(slug) : _selected.add(slug),
  );

  Future<void> _save() async {
    final ok = await ref
        .read(kidsSaveControllerProvider.notifier)
        .saveInterests(_selected);
    if (ok && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(kidsSaveControllerProvider);
    return SetupScaffold(
      step: widget.setup ? 4 : null,
      title: widget.setup ? 'Qu’est-ce qui leur plaît ?' : 'Centres d’intérêt',
      subtitle:
          'Choisissez-en quelques-uns : nous adapterons votre page '
          'd’accueil.',
      error: save.error,
      body: Wrap(
        spacing: 8,
        runSpacing: 12,
        children: [
          for (final interest in widget.interests)
            TagChip(
              key: Key('interest-${interest.slug}'),
              label: interest.name,
              tone: interest.tone,
              selected: _selected.contains(interest.slug),
              onTap: save.isLoading ? null : () => _toggle(interest.slug),
            ),
        ],
      ),
      actions: [
        AppButton(
          key: const Key('interests-continue'),
          label: widget.setup ? 'Continuer' : 'Enregistrer',
          trailingIcon: widget.setup ? Icons.arrow_forward : null,
          isLoading: save.isLoading,
          onPressed: _save,
        ),
        if (widget.onSkip != null)
          AppButton.tertiary(
            key: const Key('interests-skip'),
            label: 'Passer',
            expand: true,
            onPressed: save.isLoading ? null : widget.onSkip,
          ),
      ],
    );
  }
}
