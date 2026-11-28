// Tests reusable film and genre-filter widgets.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/widgets/chip_filter.dart';
import 'package:mymovielist/widgets/kartu_film.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('KartuFilm displays film metadata and a poster placeholder', (
    tester,
  ) async {
    final film = Film(
      id: 'film-1',
      judul: 'Film Favorit',
      genre: 'Drama',
      rating: 8.5,
      tglTonton: DateTime(2026, 1, 2),
      catatan: 'Bagus',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: KartuFilm(film: film)),
      ),
    );

    expect(find.text('Film Favorit'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('8.5'), findsOneWidget);
    expect(find.text('Ditonton 02/01/2026'), findsOneWidget);
    expect(find.byIcon(Icons.movie_outlined), findsOneWidget);
  });

  testWidgets('ChipFilter updates and reflects the selected genre', (
    tester,
  ) async {
    final controller = Get.put(FilmController());

    await tester.pumpWidget(
      const GetMaterialApp(home: Scaffold(body: ChipFilter())),
    );

    await tester.tap(find.text('Action'));
    await tester.pumpAndSettle();

    expect(controller.filterGenre.value, 'Action');
    final actionChip = tester.widget<ChoiceChip>(
      find.ancestor(of: find.text('Action'), matching: find.byType(ChoiceChip)),
    );
    expect(actionChip.selected, isTrue);
  });
}
