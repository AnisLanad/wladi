import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/core/theme/app_typography.dart';
import 'package:ecomm/core/theme/app_colors.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AppTypography', () {
    test('famille Nunito Sans sur tous les styles', () {
      for (final style in [
        AppTypography.display1,
        AppTypography.display2,
        AppTypography.display3,
        AppTypography.header1,
        AppTypography.header2,
        AppTypography.header3,
        AppTypography.body1,
        AppTypography.body2,
        AppTypography.caption,
      ]) {
        expect(style.fontFamily, 'Nunito Sans');
      }
    });

    test('letter-spacing = -2% de la taille de police', () {
      expect(AppTypography.letterSpacingFor(100), -2);
      expect(AppTypography.display1.letterSpacing, closeTo(64 * -0.02, 0.0001));
      expect(AppTypography.body1.letterSpacing, closeTo(14 * -0.02, 0.0001));
    });

    test('echelle Phone respectee (tailles en px)', () {
      expect(AppTypography.display1.fontSize, 64);
      expect(AppTypography.display2.fontSize, 48);
      expect(AppTypography.display3.fontSize, 40);
      expect(AppTypography.header1.fontSize, 28);
      expect(AppTypography.header2.fontSize, 24);
      expect(AppTypography.header3.fontSize, 18);
      expect(AppTypography.body1.fontSize, 14);
      expect(AppTypography.body2.fontSize, 12);
      expect(AppTypography.caption.fontSize, 10);
    });

    test('les graisses attendues sont exposees', () {
      expect(AppTypography.display1.fontWeight, AppTypography.bold);
      expect(AppTypography.body1Medium.fontWeight, AppTypography.medium);
      // Body regular = Nunito Sans Light (styles Phone/Body/*/regular du Figma).
      expect(AppTypography.body1.fontWeight, AppTypography.light);
      expect(AppTypography.body2.fontWeight, AppTypography.light);
      expect(AppTypography.caption.fontWeight, AppTypography.regular);
      expect(AppTypography.onboardingTitle.fontWeight, AppTypography.black);
    });
  });

  group('AppTheme.light', () {
    test('Material 3, police Nunito Sans, fond de scaffold = bgSurface', () {
      final theme = AppTheme.light;

      expect(theme.useMaterial3, isTrue);
      expect(theme.textTheme.bodyLarge?.fontFamily, 'Nunito Sans');
      expect(theme.scaffoldBackgroundColor, AppColors.bgSurface);
    });
  });
}
