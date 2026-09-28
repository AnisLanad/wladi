import 'package:ecomm/features/cart/presentation/screens/cart_screen.dart';
import 'package:ecomm/shared/widgets/guest_login_banner.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';

void main() {
  testWidgets('invite : affiche le bandeau de connexion', (tester) async {
    var loginTapped = false;

    await tester.pumpThemed(
      CartScreen(isGuest: true, onLogin: () => loginTapped = true),
    );

    expect(find.byType(GuestLoginBanner), findsOneWidget);

    await tester.tap(find.byType(GuestLoginBanner));
    await tester.pump();
    expect(loginTapped, isTrue);
  });

  testWidgets('connecte : le bandeau de connexion est absent', (tester) async {
    await tester.pumpThemed(const CartScreen(isGuest: false));

    expect(find.byType(GuestLoginBanner), findsNothing);
    expect(find.text('Panier'), findsWidgets);
  });
}
