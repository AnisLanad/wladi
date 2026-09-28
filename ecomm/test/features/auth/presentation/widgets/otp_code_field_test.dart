import 'package:ecomm/features/auth/presentation/widgets/otp_code_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../../helpers/test_app.dart';

void main() {
  testWidgets('onCompleted est appele quand les 6 chiffres sont saisis', (
    tester,
  ) async {
    final controller = TextEditingController();
    String? completed;

    await tester.pumpThemed(
      OtpCodeField(controller: controller, onCompleted: (v) => completed = v),
    );

    await tester.enterText(find.byKey(const Key('otp-input')), '123456');
    await tester.pump();

    expect(completed, '123456');
    expect(find.text('1'), findsOneWidget);
    expect(find.text('6'), findsOneWidget);
  });

  testWidgets('onChanged est appele a chaque saisie', (tester) async {
    final controller = TextEditingController();
    final values = <String>[];

    await tester.pumpThemed(
      OtpCodeField(controller: controller, onChanged: values.add),
    );

    await tester.enterText(find.byKey(const Key('otp-input')), '12');
    await tester.pump();

    expect(values, contains('12'));
  });

  testWidgets('un champ desactive n\'accepte pas la saisie', (tester) async {
    final controller = TextEditingController();

    await tester.pumpThemed(
      OtpCodeField(controller: controller, enabled: false),
    );

    final field = tester.widget<TextField>(find.byKey(const Key('otp-input')));
    expect(field.enabled, isFalse);
  });
}
