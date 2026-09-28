import 'package:ecomm/shared/widgets/guest_login_banner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/test_app.dart';

void main() {
  testWidgets('affiche le message et declenche onLogin au tap', (tester) async {
    var tapped = false;

    await tester.pumpThemed(
      GuestLoginBanner(
        message: 'Connectez-vous pour synchroniser votre panier',
        onLogin: () => tapped = true,
      ),
    );

    expect(
      find.text('Connectez-vous pour synchroniser votre panier'),
      findsOneWidget,
    );
    expect(find.text('Se connecter'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pump();

    expect(tapped, isTrue);
  });
}
