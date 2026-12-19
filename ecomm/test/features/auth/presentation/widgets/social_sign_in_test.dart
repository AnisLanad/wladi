import 'package:ecomm/core/theme/app_theme.dart';
import 'package:ecomm/features/auth/presentation/widgets/social_sign_in.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> pump(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.light,
    home: Scaffold(body: child),
  ),
);

void main() {
  testWidgets('AuthOrDivider affiche « ou »', (tester) async {
    await pump(tester, const AuthOrDivider());
    expect(find.text('ou'), findsOneWidget);
  });

  testWidgets('google : libelle, logo SVG, tap declenche onPressed', (
    tester,
  ) async {
    var taps = 0;
    await pump(tester, SocialSignInButton.google(onPressed: () => taps++));

    expect(find.text('Continuer avec Google'), findsOneWidget);
    final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(svg.bytesLoader, isA<SvgAssetLoader>());
    expect(
      (svg.bytesLoader as SvgAssetLoader).assetName,
      'assets/icons/google.svg',
    );

    await tester.tap(find.byType(TextButton));
    expect(taps, 1);
  });

  testWidgets('chargement : indicateur a la place du logo, tap ignore', (
    tester,
  ) async {
    var taps = 0;
    await pump(
      tester,
      SocialSignInButton.google(onPressed: () => taps++, isLoading: true),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(SvgPicture), findsNothing);
    await tester.tap(find.byType(TextButton));
    expect(taps, 0);
    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
  });

  testWidgets('onPressed null : desactive, logo conserve', (tester) async {
    await pump(tester, const SocialSignInButton.google(onPressed: null));

    expect(
      tester.widget<TextButton>(find.byType(TextButton)).onPressed,
      isNull,
    );
    expect(find.byType(SvgPicture), findsOneWidget);
  });

  testWidgets('constructeur generique : libelle et asset personnalises', (
    tester,
  ) async {
    await pump(
      tester,
      SocialSignInButton(
        label: 'Continuer avec Autre',
        iconAsset: 'assets/icons/google.svg',
        onPressed: () {},
      ),
    );
    expect(find.text('Continuer avec Autre'), findsOneWidget);
  });
}
