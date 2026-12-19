import 'package:ecomm/shared/widgets/app_logo.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

SvgPicture svg(WidgetTester tester) =>
    tester.widget<SvgPicture>(find.byType(SvgPicture));

String assetName(SvgPicture s) => ((s.bytesLoader) as SvgAssetLoader).assetName;

void main() {
  testWidgets('utilise le logo complet par défaut', (tester) async {
    await tester.pumpThemed(const AppLogo());
    expect(assetName(svg(tester)), AppLogo.fullAsset);
    expect(AppLogo.fullAsset, 'assets/icons/logo.svg');
  });

  testWidgets('markOnly utilise le monogramme', (tester) async {
    await tester.pumpThemed(const AppLogo(markOnly: true));
    expect(assetName(svg(tester)), AppLogo.markAsset);
    expect(AppLogo.markAsset, 'assets/icons/logo_mark.svg');
  });

  testWidgets('transmet la hauteur et le libellé sémantique', (tester) async {
    await tester.pumpThemed(const AppLogo(height: 44));
    final s = svg(tester);
    expect(s.height, 44);
    expect(s.semanticsLabel, 'Wladi');
  });

  testWidgets('hauteur par défaut 24 et filtre de couleur', (tester) async {
    await tester.pumpThemed(const AppLogo(color: Colors.red));
    final s = svg(tester);
    expect(s.height, 24);
    expect(s.colorFilter, const ColorFilter.mode(Colors.red, BlendMode.srcIn));
  });

  for (final path in [AppLogo.fullAsset, AppLogo.markAsset]) {
    test('$path existe dans le bundle et est un SVG', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final content = await rootBundle.loadString(path);
      expect(content, contains('<svg'));
    });

    testWidgets('$path se charge sans erreur', (tester) async {
      await tester.pumpThemed(SvgPicture.asset(path, height: 24));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
