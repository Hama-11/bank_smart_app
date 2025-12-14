
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bank_app/main.dart';

void main() {
  testWidgets('Affiche l’écran de connexion par défaut', (WidgetTester tester) async {
    await tester.pumpWidget(BankSmartApp());

    expect(find.text('Bank Smart'), findsOneWidget);
    expect(find.text("Se connecter"), findsOneWidget);
  });
}
