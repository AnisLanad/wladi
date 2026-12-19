import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Source d'une photo choisie par l'utilisateur.
enum PhotoSource { camera, gallery }

/// Photo choisie (octets JPEG réduits + nom de fichier).
@immutable
class PickedPhoto {
  const PickedPhoto({required this.bytes, required this.name});

  final Uint8List bytes;
  final String name;
}

/// Accès à l'appareil photo ou aux photos refusé ; [message] est prêt à
/// afficher.
class PhotoAccessDenied implements Exception {
  const PhotoAccessDenied(this.source);

  final PhotoSource source;

  String get message => source == PhotoSource.camera
      ? 'Autorisez l’accès à l’appareil photo dans les réglages du téléphone.'
      : 'Autorisez l’accès aux photos dans les réglages du téléphone.';
}

/// Sélection d'une photo (appareil photo ou galerie) ; remplaçable dans les
/// tests via [photoPickerProvider].
abstract interface class PhotoPicker {
  /// Photo choisie, ou `null` si l'utilisateur annule.
  /// Lève [PhotoAccessDenied] si l'accès est refusé.
  Future<PickedPhoto?> pick(PhotoSource source);
}

/// Implémentation `image_picker` : photo réduite (1280 px, JPEG 85 %) pour
/// un envoi rapide ; les métadonnées détaillées (lieu...) ne sont pas lues.
class DevicePhotoPicker implements PhotoPicker {
  const DevicePhotoPicker();

  static const maxSide = 1280.0;

  @override
  Future<PickedPhoto?> pick(PhotoSource source) async {
    try {
      final file = await ImagePicker().pickImage(
        source: source == PhotoSource.camera
            ? ImageSource.camera
            : ImageSource.gallery,
        maxWidth: maxSide,
        maxHeight: maxSide,
        imageQuality: 85,
        requestFullMetadata: false,
      );
      if (file == null) return null;
      return PickedPhoto(bytes: await file.readAsBytes(), name: file.name);
    } on PlatformException catch (error) {
      if (error.code.contains('access_denied')) {
        throw PhotoAccessDenied(source);
      }
      rethrow;
    }
  }
}

final photoPickerProvider = Provider<PhotoPicker>(
  (ref) => const DevicePhotoPicker(),
);
