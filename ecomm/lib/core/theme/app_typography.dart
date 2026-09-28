import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Échelle typographique Phone du Figma : famille Outfit, letter-spacing -2 %.
///
/// Les tailles Tablet / Website existent dans le Figma et seront ajoutées
/// quand ces cibles seront confirmées.
abstract final class AppTypography {
  static const fontFamily = 'Outfit';

  /// -2 % de la taille de police, en pixels logiques.
  static double letterSpacingFor(double fontSize) => fontSize * -0.02;

  static TextStyle _style(double size, FontWeight weight, {double? height}) =>
      TextStyle(
        fontFamily: fontFamily,
        fontSize: size,
        fontWeight: weight,
        height: height,
        letterSpacing: letterSpacingFor(size),
        color: AppColors.textPrimary,
      );

  static const bold = FontWeight.w700;
  static const medium = FontWeight.w500;
  static const regular = FontWeight.w400;

  // Display
  static final display1 = _style(64, bold, height: 1.1);
  static final display2 = _style(48, bold, height: 1.1);
  static final display3 = _style(40, bold, height: 1.15);

  // Header
  static final header1 = _style(28, bold, height: 1.2);
  static final header2 = _style(24, bold, height: 1.25);
  static final header3 = _style(18, medium, height: 1.3);

  // Body
  static final body1 = _style(14, regular, height: 1.4);
  static final body1Medium = _style(14, medium, height: 1.4);
  static final body1Bold = _style(14, bold, height: 1.4);
  static final body2 = _style(12, regular, height: 1.4);
  static final body2Medium = _style(12, medium, height: 1.4);
  static final body2Bold = _style(12, bold, height: 1.4);

  // Captions
  static final caption = _style(10, regular, height: 1.4);
  static final captionMedium = _style(10, medium, height: 1.4);
  static final captionBold = _style(10, bold, height: 1.4);

  /// Correspondance avec les rôles Material, exposée via `Theme.of(context).textTheme`.
  static TextTheme get textTheme => TextTheme(
    displayLarge: display1,
    displayMedium: display2,
    displaySmall: display3,
    headlineLarge: header1,
    headlineMedium: header2,
    headlineSmall: header3,
    titleLarge: header3,
    titleMedium: body1Medium,
    titleSmall: body2Medium,
    bodyLarge: body1,
    bodyMedium: body1,
    bodySmall: body2,
    labelLarge: body1Medium,
    labelMedium: body2Medium,
    labelSmall: captionMedium,
  );
}
