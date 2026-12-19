import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/loader.dart';
import '../../domain/kids_entities.dart';
import '../providers/kids_providers.dart';
import '../widgets/setup_scaffold.dart';
import '../widgets/tag_chip.dart';

/// « Pour qui achetons-nous ? » (étape 3 sur 4, Figma 173:6905) : une fiche
/// par enfant (prénom facultatif, genre, tranche d'âge).
///
/// [setup] vrai : étape de l'inscription (« Continuer » / « Passer pour
/// l'instant ») ; faux : écran « Mes enfants » du profil (« Enregistrer »).
class ChildrenScreen extends ConsumerWidget {
  const ChildrenScreen({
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
    final existing = ref.watch(myChildrenProvider);
    return existing.when(
      // En cas d'échec du chargement, on part d'une fiche vide.
      error: (_, _) => _ChildrenForm(
        initial: const [],
        setup: setup,
        onDone: onDone,
        onSkip: onSkip,
      ),
      loading: () => const Scaffold(body: Loader()),
      data: (children) => _ChildrenForm(
        initial: children,
        setup: setup,
        onDone: onDone,
        onSkip: onSkip,
      ),
    );
  }
}

/// Brouillon d'une fiche enfant (le genre et l'âge sont obligatoires).
class _Draft {
  _Draft({String firstName = '', this.gender, this.ageRange})
    : name = TextEditingController(text: firstName);

  factory _Draft.from(Child child) => _Draft(
    firstName: child.firstName,
    gender: child.gender,
    ageRange: child.ageRange,
  );

  final TextEditingController name;
  ChildGender? gender;
  AgeRange? ageRange;

  bool get isComplete => gender != null && ageRange != null;

  Child toChild() =>
      Child(firstName: name.text.trim(), gender: gender!, ageRange: ageRange!);
}

class _ChildrenForm extends ConsumerStatefulWidget {
  const _ChildrenForm({
    required this.initial,
    required this.setup,
    required this.onDone,
    this.onSkip,
  });

  final List<Child> initial;
  final bool setup;
  final VoidCallback onDone;
  final VoidCallback? onSkip;

  @override
  ConsumerState<_ChildrenForm> createState() => _ChildrenFormState();
}

class _ChildrenFormState extends ConsumerState<_ChildrenForm> {
  static const _maxChildren = 10;

  late final List<_Draft> _drafts = widget.initial.isEmpty
      ? [_Draft()]
      : widget.initial.map(_Draft.from).toList();
  bool _showErrors = false;

  @override
  void dispose() {
    for (final draft in _drafts) {
      draft.name.dispose();
    }
    super.dispose();
  }

  void _add() => setState(() => _drafts.add(_Draft()));

  void _remove(int index) =>
      setState(() => _drafts.removeAt(index).name.dispose());

  Future<void> _save() async {
    // Une fiche totalement vide (ni genre ni âge) est ignorée.
    final filled = _drafts
        .where((d) => d.gender != null || d.ageRange != null)
        .toList();
    if (filled.any((d) => !d.isComplete)) {
      setState(() => _showErrors = true);
      return;
    }
    final ok = await ref
        .read(kidsSaveControllerProvider.notifier)
        .saveChildren(filled.map((d) => d.toChild()).toList());
    if (ok && mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final save = ref.watch(kidsSaveControllerProvider);
    return SetupScaffold(
      step: widget.setup ? 3 : null,
      title: widget.setup ? 'Pour qui achetons-nous ?' : 'Mes enfants',
      subtitle:
          'Ajoutez vos enfants pour recevoir des suggestions faites pour eux. '
          'Modifiable à tout moment.',
      error: save.error,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          for (var i = 0; i < _drafts.length; i++)
            _ChildCard(
              key: ObjectKey(_drafts[i]),
              index: i,
              draft: _drafts[i],
              showErrors: _showErrors,
              onChanged: () => setState(() {}),
              onRemove: _drafts.length > 1 || !widget.setup
                  ? () => _remove(i)
                  : null,
            ),
          if (_drafts.length < _maxChildren)
            AppButton.secondary(
              key: const Key('add-child'),
              label: 'Ajouter un enfant',
              icon: Icons.add,
              onPressed: save.isLoading ? null : _add,
            ),
        ],
      ),
      actions: [
        AppButton(
          key: const Key('children-continue'),
          label: widget.setup ? 'Continuer' : 'Enregistrer',
          trailingIcon: widget.setup ? Icons.arrow_forward : null,
          isLoading: save.isLoading,
          onPressed: _save,
        ),
        if (widget.onSkip != null)
          AppButton.tertiary(
            key: const Key('children-skip'),
            label: 'Passer pour l’instant',
            expand: true,
            onPressed: save.isLoading ? null : widget.onSkip,
          ),
      ],
    );
  }
}

class _ChildCard extends StatelessWidget {
  const _ChildCard({
    super.key,
    required this.index,
    required this.draft,
    required this.showErrors,
    required this.onChanged,
    this.onRemove,
  });

  final int index;
  final _Draft draft;
  final bool showErrors;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final missing = showErrors && !draft.isComplete;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.bgSurface,
        borderRadius: BorderRadius.circular(AppTheme.radiusLg),
        border: Border.all(
          color: missing ? AppColors.borderError : AppColors.borderPrimary,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Enfant ${index + 1}',
                  style: AppTypography.header3.copyWith(
                    fontWeight: AppTypography.bold,
                  ),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: 'Retirer cet enfant',
                  onPressed: onRemove,
                  icon: const Icon(Icons.close),
                  color: AppColors.iconSecondary,
                ),
            ],
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: draft.name,
            label: 'Prénom (facultatif)',
            hint: 'ex. Yacine',
            prefixIcon: Icons.person_outline,
            textInputAction: TextInputAction.done,
          ),
          const SizedBox(height: 16),
          Text('Genre', style: AppTypography.body1Medium),
          const SizedBox(height: 4),
          Row(
            children: [
              for (final gender in ChildGender.values)
                Expanded(
                  child: InkWell(
                    onTap: () {
                      draft.gender = gender;
                      onChanged();
                    },
                    borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                    child: Row(
                      children: [
                        Radio<ChildGender>(
                          value: gender,
                          // ignore: deprecated_member_use
                          groupValue: draft.gender,
                          // ignore: deprecated_member_use
                          onChanged: (value) {
                            draft.gender = value;
                            onChanged();
                          },
                          activeColor: AppColors.bgMain,
                        ),
                        Text(gender.label, style: AppTypography.body1),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text('Tranche d’âge', style: AppTypography.body1Medium),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final age in AgeRange.values)
                TagChip(
                  label: '${age.label} ans',
                  minWidth: 88,
                  selected: draft.ageRange == age,
                  onTap: () {
                    draft.ageRange = age;
                    onChanged();
                  },
                ),
            ],
          ),
          if (missing) ...[
            const SizedBox(height: 8),
            Text(
              'Choisissez le genre et la tranche d’âge.',
              style: AppTypography.body2.copyWith(color: AppColors.textError),
            ),
          ],
        ],
      ),
    );
  }
}
