import 'package:flutter/material.dart';

import '../../core/media/photo_picker.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';

/// Feuille « Prendre une photo / Choisir dans la galerie » ; renvoie la source
/// choisie, ou `null` si l'utilisateur ferme la feuille.
Future<PhotoSource?> showPhotoSourceSheet(BuildContext context) =>
    showModalBottomSheet<PhotoSource>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.bgPrimary,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _SourceTile(
              icon: Icons.photo_camera_outlined,
              label: 'Prendre une photo',
              source: PhotoSource.camera,
            ),
            _SourceTile(
              icon: Icons.photo_library_outlined,
              label: 'Choisir dans la galerie',
              source: PhotoSource.gallery,
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

class _SourceTile extends StatelessWidget {
  const _SourceTile({
    required this.icon,
    required this.label,
    required this.source,
  });

  final IconData icon;
  final String label;
  final PhotoSource source;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: AppColors.iconPrimary),
    title: Text(label, style: AppTypography.body1),
    onTap: () => Navigator.of(context).pop(source),
  );
}
