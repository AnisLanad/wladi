import 'package:flutter/painting.dart';

/// Primitives de la page Figma « Colors + Typography » (collection
/// `Colors-layer-01`, valeurs exactes relevées le 2026-09-28).
///
/// Seuls les paliers utilisés par les tokens sont déclarés.
/// Privées : les widgets consomment uniquement les tokens sémantiques
/// d'[AppColors].
abstract final class _Palette {
  static const blue50 = Color(0xFFF5FEFF);
  static const blue100 = Color(0xFFDBFAFF);
  static const blue500 = Color(0xFF2AA4E7);
  static const blue600 = Color(0xFF2080D6);
  static const blue700 = Color(0xFF0A60AD);

  static const yellow50 = Color(0xFFFFFDE6);
  static const yellow300 = Color(0xFFFFE033);
  static const yellow500 = Color(0xFFFFD600);
  static const yellow600 = Color(0xFFD4B200);

  static const green50 = Color(0xFFEAFFF2);
  static const green400 = Color(0xFF56FF9A);
  static const green500 = Color(0xFF30FA82);
  static const green600 = Color(0xFF14D161);
  static const green700 = Color(0xFF00A844);

  static const red50 = Color(0xFFFFECEC);
  static const red400 = Color(0xFFFF4D4D);
  static const red500 = Color(0xFFE53935);
  static const red600 = Color(0xFFC62828);

  static const grey0 = Color(0xFFFFFFFF);
  static const grey50 = Color(0xFFFDFDFD);
  static const grey100 = Color(0xFFF5F5F5);
  static const grey200 = Color(0xFFE5E5E5);
  static const grey300 = Color(0xFFD4D4D4);
  static const grey400 = Color(0xFFA3A3A3);
  static const grey500 = Color(0xFF737373);
  static const grey700 = Color(0xFF4B4B4B);
  static const grey800 = Color(0xFF2E2E2E);
  static const grey900 = Color(0xFF121212);
}

/// Tokens sémantiques `[category]/[component]/[property]/[state]`.
abstract final class AppColors {
  // text/*
  static const textPrimary = _Palette.grey900;
  static const textSecondary = _Palette.grey500;
  static const textTertiary = _Palette.grey400;
  static const textLight = _Palette.grey200;
  static const textDisabled = _Palette.grey300;
  static const textInverse = _Palette.grey50;
  static const textMain = _Palette.blue500;
  static const textSuccess = _Palette.green700;
  static const textWarning = _Palette.yellow500;
  static const textError = _Palette.red500;

  // bg/*
  static const bgPrimary = _Palette.grey50;
  static const bgSecondary = _Palette.grey100;
  static const bgTertiary = _Palette.grey200;
  static const bgInverse = _Palette.grey900;
  static const bgSurface = _Palette.grey0;
  static const bgMain = _Palette.blue500;
  static const bgMainSubtle = _Palette.blue50;
  static const bgOverlay = Color(0x80171717);

  // border/*
  static const borderPrimary = _Palette.grey200;
  static const borderSecondary = _Palette.grey300;
  static const borderMain = _Palette.blue500;
  static const borderStrong = _Palette.grey400;
  static const borderInverse = _Palette.grey700;
  static const borderFocus = _Palette.blue500;
  static const borderSuccess = _Palette.green400;
  static const borderWarning = _Palette.yellow300;
  static const borderError = _Palette.red400;
  static const borderDisabled = _Palette.grey200;

  // icon/*
  static const iconPrimary = _Palette.grey900;
  static const iconSecondary = _Palette.grey500;
  static const iconDisabled = _Palette.grey300;
  static const iconMain = _Palette.blue500;
  static const iconInverse = _Palette.grey50;
  static const iconTertiary = _Palette.grey300;
  static const iconSuccess = _Palette.green500;
  static const iconWarning = _Palette.yellow500;
  static const iconError = _Palette.red500;

  // button/primary/* (fond noir des maquettes)
  static const buttonPrimaryBg = _Palette.grey900;
  static const buttonPrimaryBgHover = _Palette.grey800;
  static const buttonPrimaryBgPressed = _Palette.grey700;
  static const buttonPrimaryBgDisabled = _Palette.grey200;
  static const buttonPrimaryText = _Palette.grey50;
  static const buttonPrimaryTextDisabled = _Palette.grey400;

  // button/secondary/* (contour)
  static const buttonSecondaryBg = _Palette.grey0;
  static const buttonSecondaryBgHover = _Palette.grey100;
  static const buttonSecondaryBgPressed = _Palette.grey200;
  static const buttonSecondaryBgDisabled = _Palette.grey50;
  static const buttonSecondaryBorder = _Palette.grey300;
  static const buttonSecondaryBorderDisabled = _Palette.grey200;
  static const buttonSecondaryText = _Palette.grey900;
  static const buttonSecondaryTextDisabled = _Palette.grey300;

  // button/tertiary/* (texte seul, couleur de marque)
  static const buttonTertiaryText = _Palette.blue500;
  static const buttonTertiaryTextHover = _Palette.blue600;
  static const buttonTertiaryTextPressed = _Palette.blue700;
  static const buttonTertiaryTextDisabled = _Palette.grey300;
  static const buttonTertiaryBgHover = _Palette.blue50;
  static const buttonTertiaryBgPressed = _Palette.blue100;

  // input/*
  static const inputBg = _Palette.grey0;
  static const inputBgDisabled = _Palette.grey100;
  static const inputBorder = _Palette.grey200;
  static const inputBorderFocus = _Palette.blue500;
  static const inputBorderError = _Palette.red500;
  static const inputBorderDisabled = _Palette.grey200;
  static const inputBorderHover = _Palette.grey300;
  static const inputStateSuccess = _Palette.blue50;
  static const inputStateError = _Palette.red50;
  static const inputText = _Palette.grey900;
  static const inputTextDisabled = _Palette.grey300;
  static const inputPlaceholder = _Palette.grey400;
  static const inputLabel = _Palette.grey900;
  static const inputHelper = _Palette.grey500;

  // alert/{success,warning,error}/*
  static const alertSuccessBg = _Palette.green50;
  static const alertSuccessBorder = _Palette.green600;
  static const alertSuccessIcon = _Palette.green600;
  static const alertSuccessText = _Palette.green600;
  static const alertWarningBg = _Palette.yellow50;
  static const alertWarningBorder = _Palette.yellow600;
  static const alertWarningIcon = _Palette.yellow600;
  static const alertWarningText = _Palette.yellow600;
  static const alertErrorBg = _Palette.red50;
  static const alertErrorBorder = _Palette.red600;
  static const alertErrorIcon = _Palette.red600;
  static const alertErrorText = _Palette.red600;

  // bg/{success,warning,error}/* (fonds de statut)
  static const bgSuccess = _Palette.green50;
  static const bgWarning = _Palette.yellow50;
  static const bgError = _Palette.red50;

  // disabled/*
  static const disabledBg = _Palette.grey200;
  static const disabledBorder = _Palette.grey200;
  static const disabledIcon = _Palette.grey300;
  static const disabledText = _Palette.grey400;

  // divider, loader, navigation
  static const divider = _Palette.grey200;
  static const loader = _Palette.blue500;
  static const loaderTrack = _Palette.blue100;
  static const navItemActive = _Palette.blue500;
  static const navItemInactive = _Palette.grey500;
  static const navBg = _Palette.grey50;
  static const navBorder = _Palette.grey200;
}
