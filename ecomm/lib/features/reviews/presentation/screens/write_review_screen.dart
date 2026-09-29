import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failure_mapper.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_network_image.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/app_text_field.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../../../../shared/widgets/rating_stars.dart';
import '../../domain/review_entities.dart';
import '../providers/reviews_providers.dart';

/// Photos maximum par avis (`REVIEW_MAX_IMAGES` côté API).
const maxReviewPhotos = 4;
const reviewTitleMaxLength = 120;
const reviewCommentMaxLength = 2000;

/// Libellé de la note saisie.
String ratingLabel(int rating) => switch (rating) {
  1 => 'Très décevant',
  2 => 'Décevant',
  3 => 'Correct',
  4 => 'Bien',
  5 => 'Excellent',
  _ => 'Touchez les étoiles pour noter',
};

/// Sélection de photos (galerie), injectable pour les tests.
abstract interface class ReviewPhotoPicker {
  Future<List<ReviewPhoto>> pick({required int limit});
}

class DeviceReviewPhotoPicker implements ReviewPhotoPicker {
  const DeviceReviewPhotoPicker();

  @override
  Future<List<ReviewPhoto>> pick({required int limit}) async {
    // Photos compressées : l'API limite chaque image à 2 Mo.
    final files = await ImagePicker().pickMultiImage(
      imageQuality: 80,
      maxWidth: 1280,
      maxHeight: 1280,
      limit: limit < 2 ? null : limit,
    );
    return [
      for (final file in files.take(limit))
        ReviewPhoto(bytes: await file.readAsBytes(), filename: file.name),
    ];
  }
}

final reviewPhotoPickerProvider = Provider<ReviewPhotoPicker>(
  (ref) => const DeviceReviewPhotoPicker(),
);

/// « Rédiger un avis » : depuis une commande livrée (suivi, Figma 32) ou le
/// détail produit. Si le client a déjà noté le produit, l'écran passe en
/// modification (l'avis repasse en validation) et propose la suppression.
class WriteReviewScreen extends ConsumerWidget {
  const WriteReviewScreen({
    super.key,
    required this.productId,
    this.productName,
    this.productImage,
    this.orderId,
    this.onDone,
  });

  final String productId;
  final String? productName;
  final String? productImage;

  /// Commande livrée d'origine (facultative).
  final String? orderId;

  /// Après enregistrement / suppression (retour à l'écran précédent).
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(reviewEditorProvider(productId));
    return Scaffold(
      appBar: AppBar(
        title: Text(
          async.valueOrNull?.isEditing ?? false
              ? 'Modifier mon avis'
              : 'Donner mon avis',
        ),
      ),
      body: async.when(
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(reviewEditorProvider(productId)),
        ),
        data: (state) => _ReviewForm(
          productId: productId,
          productName: productName,
          productImage: productImage,
          orderId: orderId,
          editor: state,
          onDone: onDone,
        ),
      ),
    );
  }
}

class _ReviewForm extends ConsumerStatefulWidget {
  const _ReviewForm({
    required this.productId,
    required this.productName,
    required this.productImage,
    required this.orderId,
    required this.editor,
    required this.onDone,
  });

  final String productId;
  final String? productName;
  final String? productImage;
  final String? orderId;
  final ReviewEditorState editor;
  final VoidCallback? onDone;

  @override
  ConsumerState<_ReviewForm> createState() => _ReviewFormState();
}

class _ReviewFormState extends ConsumerState<_ReviewForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _comment;
  late int _rating;
  var _photos = <ReviewPhoto>[];
  late bool _keepExistingPhotos;
  var _submitted = false;
  var _saving = false;
  String? _error;

  Review? get _existing => widget.editor.existing;

  List<String> get _existingPhotos =>
      _keepExistingPhotos ? _existing?.images ?? const [] : const [];

  int get _photoCount => _photos.length + _existingPhotos.length;

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: _existing?.title ?? '');
    _comment = TextEditingController(text: _existing?.comment ?? '');
    _rating = _existing?.rating ?? 0;
    _keepExistingPhotos = true;
  }

  @override
  void dispose() {
    _title.dispose();
    _comment.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    // Ajouter des photos à un avis existant remplace les anciennes.
    final limit = maxReviewPhotos - _photos.length;
    if (limit <= 0) return;
    try {
      final picked = await ref
          .read(reviewPhotoPickerProvider)
          .pick(limit: limit);
      if (picked.isEmpty || !mounted) return;
      setState(() {
        _keepExistingPhotos = false;
        _photos = [..._photos, ...picked].take(maxReviewPhotos).toList();
      });
    } catch (_) {
      if (mounted) showAppSnackBar(context, 'Impossible d’ajouter la photo.');
    }
  }

  Future<void> _submit() async {
    setState(() => _submitted = true);
    if (_rating == 0 || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final draft = ReviewDraft(
      rating: _rating,
      title: _title.text,
      comment: _comment.text,
      orderId: widget.orderId,
      photos: _photos,
      removePhotos: !_keepExistingPhotos && _photos.isEmpty,
    );
    try {
      final review = await ref
          .read(reviewEditorProvider(widget.productId).notifier)
          .submit(draft);
      if (!mounted) return;
      showAppSnackBar(
        context,
        review.status == ReviewStatus.approved
            ? 'Merci ! Votre avis est publié.'
            : 'Merci ! Votre avis sera publié après validation.',
      );
      widget.onDone?.call();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = mapToFailure(error).message;
        });
      }
    }
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer mon avis ?'),
        content: const Text('Votre note et votre commentaire seront effacés.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          TextButton(
            key: const Key('review-delete-confirm'),
            onPressed: () => Navigator.of(context).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.textError),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _saving = true);
    try {
      await ref.read(reviewEditorProvider(widget.productId).notifier).delete();
      if (!mounted) return;
      showAppSnackBar(context, 'Votre avis a été supprimé.');
      widget.onDone?.call();
    } catch (error) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = mapToFailure(error).message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final existing = _existing;
    if (!widget.editor.canSubmit) {
      return ErrorState(
        icon: Icons.rate_review_outlined,
        title: 'Avis indisponible',
        message:
            'Vous pourrez donner votre avis une fois ce produit reçu '
            '(commande livrée).',
      );
    }
    return Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _ProductHeader(name: widget.productName, image: widget.productImage),
          const SizedBox(height: 16),
          if (existing?.status == ReviewStatus.rejected) ...[
            AppAlert.error(
              title: 'Votre avis n’a pas été publié',
              message: existing!.rejectionReason.isEmpty
                  ? 'Modifiez-le pour le soumettre à nouveau.'
                  : existing.rejectionReason,
            ),
            const SizedBox(height: 16),
          ] else if (existing != null) ...[
            const AppAlert.warning(
              message:
                  'Une fois modifié, votre avis sera de nouveau vérifié '
                  'avant publication.',
            ),
            const SizedBox(height: 16),
          ],
          Text('Votre note', style: AppTypography.body1Medium),
          const SizedBox(height: 8),
          Row(
            children: [
              RatingStars(
                key: const Key('review-rating-input'),
                rating: _rating.toDouble(),
                size: 32,
                onChanged: _saving
                    ? null
                    : (value) => setState(() => _rating = value),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  ratingLabel(_rating),
                  style: AppTypography.body2.copyWith(
                    color: _rating == 0
                        ? AppColors.textTertiary
                        : AppColors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (_submitted && _rating == 0)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Choisissez une note de 1 à 5 étoiles.',
                style: AppTypography.body2.copyWith(color: AppColors.textError),
              ),
            ),
          const SizedBox(height: 20),
          AppTextField(
            key: const Key('review-title'),
            controller: _title,
            label: 'Titre (facultatif)',
            hint: 'Résumez votre avis',
            enabled: !_saving,
            textInputAction: TextInputAction.next,
            validator: (value) =>
                (value ?? '').trim().length > reviewTitleMaxLength
                ? '$reviewTitleMaxLength caractères maximum.'
                : null,
          ),
          const SizedBox(height: 16),
          AppTextField(
            key: const Key('review-comment'),
            controller: _comment,
            label: 'Commentaire (facultatif)',
            hint: 'Qualité, taille, livraison…',
            enabled: !_saving,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            validator: (value) =>
                (value ?? '').trim().length > reviewCommentMaxLength
                ? '$reviewCommentMaxLength caractères maximum.'
                : null,
          ),
          const SizedBox(height: 20),
          Text(
            'Photos ($_photoCount/$maxReviewPhotos)',
            style: AppTypography.body1Medium,
          ),
          const SizedBox(height: 8),
          _PhotosRow(
            existing: _existingPhotos,
            picked: _photos,
            canAdd: !_saving && _photos.length < maxReviewPhotos,
            onAdd: _addPhotos,
            onRemoveExisting: () => setState(() => _keepExistingPhotos = false),
            onRemovePicked: (index) =>
                setState(() => _photos = [..._photos]..removeAt(index)),
          ),
          if (existing != null && existing.images.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Ajouter des photos remplace les précédentes.',
                style: AppTypography.caption.copyWith(
                  color: AppColors.textTertiary,
                ),
              ),
            ),
          if (_error != null) ...[
            const SizedBox(height: 16),
            AppAlert.error(message: _error!),
          ],
          const SizedBox(height: 24),
          AppButton(
            key: const Key('review-submit'),
            label: existing == null ? 'Publier mon avis' : 'Enregistrer',
            isLoading: _saving,
            onPressed: _saving ? null : _submit,
          ),
          if (existing != null) ...[
            const SizedBox(height: 8),
            Center(
              child: AppButton.tertiary(
                key: const Key('review-delete'),
                label: 'Supprimer mon avis',
                onPressed: _saving ? null : _delete,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _ProductHeader extends StatelessWidget {
  const _ProductHeader({required this.name, required this.image});

  final String? name;
  final String? image;

  @override
  Widget build(BuildContext context) {
    if ((name ?? '').isEmpty) return const SizedBox.shrink();
    return Row(
      spacing: 12,
      children: [
        SizedBox.square(
          dimension: 56,
          child: AppNetworkImage(
            url: image,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          ),
        ),
        Expanded(
          child: Text(
            name!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.body1Medium,
          ),
        ),
      ],
    );
  }
}

class _PhotosRow extends StatelessWidget {
  const _PhotosRow({
    required this.existing,
    required this.picked,
    required this.canAdd,
    required this.onAdd,
    required this.onRemoveExisting,
    required this.onRemovePicked,
  });

  final List<String> existing;
  final List<ReviewPhoto> picked;
  final bool canAdd;
  final VoidCallback onAdd;
  final VoidCallback onRemoveExisting;
  final ValueChanged<int> onRemovePicked;

  static const _size = 72.0;

  Widget _thumb(Widget image, VoidCallback onRemove) => SizedBox.square(
    dimension: _size,
    child: Stack(
      fit: StackFit.expand,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: image,
        ),
        Positioned(
          top: 2,
          right: 2,
          child: Material(
            color: AppColors.bgOverlay,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onRemove,
              child: const Padding(
                padding: EdgeInsets.all(2),
                child: Icon(
                  Icons.close,
                  size: 16,
                  color: AppColors.iconInverse,
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final url in existing)
        _thumb(AppNetworkImage(url: url), onRemoveExisting),
      for (final (index, photo) in picked.indexed)
        _thumb(
          Image.memory(
            Uint8List.fromList(photo.bytes),
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const ColoredBox(
              color: AppColors.bgTertiary,
              child: Icon(Icons.image_outlined, color: AppColors.iconSecondary),
            ),
          ),
          () => onRemovePicked(index),
        ),
      if (canAdd)
        Semantics(
          button: true,
          label: 'Ajouter des photos',
          child: InkWell(
            key: const Key('review-add-photo'),
            onTap: onAdd,
            borderRadius: BorderRadius.circular(AppTheme.radiusSm),
            child: Container(
              width: _size,
              height: _size,
              decoration: BoxDecoration(
                color: AppColors.bgSecondary,
                borderRadius: BorderRadius.circular(AppTheme.radiusSm),
                border: Border.all(color: AppColors.borderPrimary),
              ),
              child: const Icon(
                Icons.add_a_photo_outlined,
                color: AppColors.iconSecondary,
              ),
            ),
          ),
        ),
    ],
  );
}
