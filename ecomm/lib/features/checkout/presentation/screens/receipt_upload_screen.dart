import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/errors/failure.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../shared/widgets/app_alert.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_snackbar.dart';
import '../../../../shared/widgets/error_state.dart';
import '../../../../shared/widgets/loader.dart';
import '../providers/checkout_providers.dart';
import '../widgets/bank_details_box.dart';
import '../widgets/receipt_status_banner.dart';

/// Taille maximale acceptée par l'API.
const receiptMaxBytes = 5 * 1024 * 1024;

/// Fichier de reçu choisi (photo, image de la galerie ou PDF).
class PickedReceipt {
  const PickedReceipt({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;

  bool get isPdf => name.toLowerCase().endsWith('.pdf');
}

/// Sources de fichier ; remplaçables dans les tests.
abstract interface class ReceiptPicker {
  Future<PickedReceipt?> takePhoto();

  Future<PickedReceipt?> pickImage();

  Future<PickedReceipt?> pickPdf();
}

class DeviceReceiptPicker implements ReceiptPicker {
  const DeviceReceiptPicker();

  Future<PickedReceipt?> _fromImage(ImageSource source) async {
    // Compression JPEG : les photos d'appareil dépassent souvent 5 Mo.
    final file = await ImagePicker().pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 2000,
    );
    if (file == null) return null;
    return PickedReceipt(name: file.name, bytes: await file.readAsBytes());
  }

  @override
  Future<PickedReceipt?> takePhoto() => _fromImage(ImageSource.camera);

  @override
  Future<PickedReceipt?> pickImage() => _fromImage(ImageSource.gallery);

  @override
  Future<PickedReceipt?> pickPdf() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (file == null) return null;
    return PickedReceipt(
      name: file.name,
      bytes: await file.xFile.readAsBytes(),
    );
  }
}

final receiptPickerProvider = Provider<ReceiptPicker>(
  (ref) => const DeviceReceiptPicker(),
);

/// Envoi du reçu de paiement (to-do Figma « receipt ») : coordonnées de
/// virement, état du dernier reçu, prise de photo / import, aperçu, envoi.
class ReceiptUploadScreen extends ConsumerStatefulWidget {
  const ReceiptUploadScreen({super.key, required this.orderId});

  final String orderId;

  @override
  ConsumerState<ReceiptUploadScreen> createState() =>
      _ReceiptUploadScreenState();
}

class _ReceiptUploadScreenState extends ConsumerState<ReceiptUploadScreen> {
  PickedReceipt? _file;
  String? _error;
  bool _sending = false;

  Future<void> _pick(Future<PickedReceipt?> Function() source) async {
    try {
      final file = await source();
      if (file == null || !mounted) return;
      setState(() {
        _error = file.bytes.length > receiptMaxBytes
            ? 'Le fichier dépasse 5 Mo.'
            : null;
        _file = _error == null ? file : null;
      });
    } on Exception {
      if (mounted) {
        setState(
          () =>
              _error = 'Impossible d’accéder au fichier ou à l’appareil photo.',
        );
      }
    }
  }

  Future<void> _send() async {
    final file = _file;
    if (file == null) return;
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      await ref
          .read(orderActionsProvider)
          .submitReceipt(
            widget.orderId,
            bytes: file.bytes,
            filename: file.name,
          );
      if (!mounted) return;
      showAppSnackBar(context, 'Reçu envoyé. Nous vous tiendrons informé.');
      setState(() => _file = null);
      if (context.canPop()) context.pop();
    } on Failure catch (failure) {
      if (mounted) setState(() => _error = failure.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(placedOrderProvider(widget.orderId));
    final picker = ref.watch(receiptPickerProvider);
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text('Reçu de paiement'),
        leading: context.canPop()
            ? IconButton(
                tooltip: 'Retour',
                icon: const Icon(Icons.arrow_back_ios_new),
                onPressed: context.pop,
              )
            : null,
        bottom: const PreferredSize(
          preferredSize: Size.fromHeight(1),
          child: Divider(height: 1),
        ),
      ),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Loader(),
        error: (error, _) => ErrorState.fromError(
          error,
          onRetry: () => ref.invalidate(placedOrderProvider(widget.orderId)),
        ),
        data: (order) => ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(
              'Commande ${order.number}',
              style: AppTypography.header3.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            if (order.receipt != null) ...[
              ReceiptStatusBanner(order: order),
              const SizedBox(height: 12),
            ],
            if (order.bankDetails != null) ...[
              BankDetailsBox(details: order.bankDetails!),
              const SizedBox(height: 16),
            ],
            if (order.canSubmitReceipt) ...[
              if (_error != null) ...[
                AppAlert.error(message: _error!),
                const SizedBox(height: 12),
              ],
              _Preview(
                file: _file,
                onClear: () => setState(() => _file = null),
              ),
              const SizedBox(height: 12),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: _SourceButton(
                      icon: Icons.photo_camera_outlined,
                      label: 'Photo',
                      onTap: () => _pick(picker.takePhoto),
                    ),
                  ),
                  Expanded(
                    child: _SourceButton(
                      icon: Icons.image_outlined,
                      label: 'Galerie',
                      onTap: () => _pick(picker.pickImage),
                    ),
                  ),
                  Expanded(
                    child: _SourceButton(
                      icon: Icons.picture_as_pdf_outlined,
                      label: 'PDF',
                      onTap: () => _pick(picker.pickPdf),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Formats acceptés : JPG, PNG, WebP ou PDF (5 Mo max).',
                style: AppTypography.body2.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ] else if (order.receipt == null)
              const AppAlert.warning(
                message: 'Cette commande n’attend pas de reçu de paiement.',
              ),
          ],
        ),
      ),
      bottomNavigationBar: (async.valueOrNull?.canSubmitReceipt ?? false)
          ? DecoratedBox(
              decoration: const BoxDecoration(
                color: AppColors.bgSurface,
                border: Border(top: BorderSide(color: AppColors.borderPrimary)),
              ),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: AppButton(
                    label: 'Envoyer le reçu',
                    isLoading: _sending,
                    onPressed: _file == null || _sending ? null : _send,
                  ),
                ),
              ),
            )
          : null,
    );
  }
}

class _SourceButton extends StatelessWidget {
  const _SourceButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) =>
      AppButton.secondary(label: label, icon: icon, onPressed: onTap);
}

/// Zone d'aperçu (pointillés tant qu'aucun fichier n'est choisi).
class _Preview extends StatelessWidget {
  const _Preview({required this.file, required this.onClear});

  final PickedReceipt? file;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final file = this.file;
    if (file == null) {
      return CustomPaint(
        painter: const DashedBorderPainter(
          color: AppColors.borderStrong,
          radius: AppTheme.radiusSm,
        ),
        child: SizedBox(
          height: 160,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                const Icon(
                  Icons.receipt_long_outlined,
                  color: AppColors.iconSecondary,
                  size: 32,
                ),
                Text(
                  'Ajoutez la photo ou le PDF de votre reçu',
                  style: AppTypography.body1.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTheme.radiusSm),
          child: file.isPdf
              ? Container(
                  height: 160,
                  width: double.infinity,
                  color: AppColors.bgSecondary,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    spacing: 8,
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        color: AppColors.iconError,
                        size: 40,
                      ),
                      Text(
                        file.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTypography.body1,
                      ),
                    ],
                  ),
                )
              : Image.memory(
                  file.bytes,
                  height: 240,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  semanticLabel: 'Aperçu du reçu',
                ),
        ),
        Positioned(
          top: 8,
          right: 8,
          child: IconButton.filledTonal(
            tooltip: 'Retirer le fichier',
            icon: const Icon(Icons.close),
            onPressed: onClear,
          ),
        ),
      ],
    );
  }
}
