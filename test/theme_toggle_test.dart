// Tests switching the app theme from the profile tab.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/main.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('profile switch changes between light and dark themes', (
    tester,
  ) async {
    Get.put(FilmController());
    await tester.pumpWidget(const MainApp());

    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(Get.isDarkMode, isFalse);

    await tester.tap(find.text('Mode Gelap'));
    await tester.pumpAndSettle();

    expect(Get.isDarkMode, isTrue);
    expect(
      Theme.of(tester.element(find.text('Profil').first)).brightness,
      Brightness.dark,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );

    await tester.tap(find.text('Mode Gelap'));
    await tester.pumpAndSettle();
    expect(Get.isDarkMode, isFalse);
  });
}
