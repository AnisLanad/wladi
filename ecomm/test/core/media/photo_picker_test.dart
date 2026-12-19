import 'package:ecomm/core/media/photo_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('PhotoAccessDenied : message selon la source', () {
    expect(
      const PhotoAccessDenied(PhotoSource.camera).message,
      contains('appareil photo'),
    );
    expect(
      const PhotoAccessDenied(PhotoSource.gallery).message,
      contains('photos'),
    );
  });

  test('photoPickerProvider par défaut : DevicePhotoPicker', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(photoPickerProvider), isA<DevicePhotoPicker>());
  });

  test('DevicePhotoPicker : photo réduite à 1280 px', () {
    expect(DevicePhotoPicker.maxSide, 1280);
  });
}
