import 'package:flutter/painting.dart';

/// Primitives de la page Figma « Colors + Typography » du fichier **Wladi**
/// (clé `JX8ljdkQyaDYjTf4fydNZI`, collection `Colors-layer-01`, valeurs
/// relevées le 2026-11-11 lors du rebranding Ecom → Wladi : bleu de marque
/// `#3585EB`, gris chauds, verts adoucis, nouvelle échelle `pink`).
///
/// Seuls les paliers utilisés par les tokens sont déclarés.
/// Privées : les widgets consomment uniquement les tokens sémantiques
/// d'[AppColors].
abstract final class _Palette {
  static const blue50 = Color(0xFFF6FAFF);
  static const blue100 = Color(0xFFE7F1FF);
  static const blue400 = Color(0xFF66A6FC);
  static const blue500 = Color(0xFF3585EB);
  static const blue600 = Color(0xFF2E72CC);
  static const blue700 = Color(0xFF275EAC);

  static const pink50 = Color(0xFFFFF5F8);
  static const pink100 = Color(0xFFFFE8F0);
  static const pink400 = Color(0xFFFD91B6);
  static const pink500 = Color(0xFFFD72A1);
  static const pink600 = Color(0xFFDD5E8A);

  static const yellow50 = Color(0xFFFEFCEE);
  static const yellow300 = Color(0xFFF8EA82);
  static const yellow400 = Color(0xFFF6E358);
  static const yellow500 = Color(0xFFE2C730);
  static const yellow600 = Color(0xFFB5A539);

  static const green50 = Color(0xFFF3F9F8);
  static const green400 = Color(0xFF89C7B4);
  static const green500 = Color(0xFF6EA897);
  static const green600 = Color(0xFF588F7E);
  static const green700 = Color(0xFF457869);

  static const red50 = Color(0xFFFFECEC);
  static const red400 = Color(0xFFFF4D4D);
  static const red500 = Color(0xFFE53935);
  static const red600 = Color(0xFFC62828);

  static const grey0 = Color(0xFFFFFFFF);
  static const grey50 = Color(0xFFFDFDFC);
  static const grey100 = Color(0xFFF6F4F0);
  static const grey200 = Color(0xFFEAE8E5);
  static const grey300 = Color(0xFFD8D6D5);
  static const grey400 = Color(0xFFAEABAF);
  static const grey500 = Color(0xFF87858C);
  static const grey700 = Color(0xFF585562);
  static const grey900 = Color(0xFF292638);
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
  static const bgOverlay = Color(0x80292638);

  // accent/* (rose Wladi : prix promo, onglet actif, mises en avant)
  static const textAccent = _Palette.pink500;
  static const bgAccent = _Palette.pink500;
  static const bgAccentHover = _Palette.pink600;
  static const bgAccentSubtle = _Palette.pink50;
  static const bgAccentMuted = _Palette.pink100;
  static const borderAccent = _Palette.pink500;

  // tag/* : puces colorées des centres d'intérêt et des tranches d'âge
  // (écrans Figma 173:6905 et 173:6990).
  static const tagPinkBg = _Palette.pink400;
  static const tagBlueBg = _Palette.blue400;
  static const tagGreenBg = _Palette.green400;
  static const tagYellowBg = _Palette.yellow400;
  static const tagText = _Palette.grey50;
  static const tagTextOnLight = _Palette.grey900;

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
  static const iconPrimary = _Palette.grey700;
  static const iconSecondary = _Palette.grey500;
  static const iconDisabled = _Palette.grey300;
  static const iconMain = _Palette.blue500;
  static const iconInverse = _Palette.grey50;
  static const iconTertiary = _Palette.grey300;
  static const iconSuccess = _Palette.green500;
  static const iconWarning = _Palette.yellow500;
  static const iconError = _Palette.red500;

  // button/primary/* (pilule bleue du composant `Button` Wladi)
  static const buttonPrimaryBg = _Palette.blue500;
  static const buttonPrimaryBgHover = _Palette.blue600;
  static const buttonPrimaryBgPressed = _Palette.blue700;
  static const buttonPrimaryBgDisabled = _Palette.grey200;
  static const buttonPrimaryText = _Palette.grey50;
  static const buttonPrimaryTextDisabled = _Palette.grey0;

  // button/secondary/* (contour)
  static const buttonSecondaryBg = _Palette.grey0;
  static const buttonSecondaryBgHover = _Palette.grey100;
  static const buttonSecondaryBgPressed = _Palette.grey200;
  static const buttonSecondaryBgDisabled = _Palette.grey50;
  static const buttonSecondaryBorder = _Palette.grey200;
  static const buttonSecondaryBorderDisabled = _Palette.grey300;
  static const buttonSecondaryText = _Palette.grey700;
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
  static const navItemActive = _Palette.pink500;
  static const navItemInactive = _Palette.grey500;
  static const navBg = _Palette.grey0;
  static const navBorder = _Palette.grey200;
}
