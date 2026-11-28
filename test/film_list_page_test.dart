// Tests reactive catalog filtering and the add-film snackbar entry point.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/pages/film_list_page.dart';

Film buatFilm({required String id, required String genre}) {
  return Film(
    id: id,
    judul: 'Film $id',
    genre: genre,
    rating: 7.5,
    tglTonton: DateTime(2026, 1, 1),
    catatan: '',
  );
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('filters the visible film list when a genre chip is selected', (
    tester,
  ) async {
    final controller = Get.put(FilmController());
    controller
      ..tambahFilm(buatFilm(id: 'drama', genre: 'Drama'))
      ..tambahFilm(buatFilm(id: 'action', genre: 'Action'));

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    expect(find.text('Film drama'), findsOneWidget);
    expect(find.text('Film action'), findsOneWidget);

    final actionChip = find.byType(ChoiceChip).at(1);
    await tester.tap(actionChip);
    await tester.pumpAndSettle();

    expect(controller.filterGenre.value, 'Action');
    expect(find.text('Film action'), findsOneWidget);
    expect(find.text('Film drama'), findsNothing);
  });

  testWidgets('FAB shows snackbar with the TAMBAH action', (tester) async {
    Get.put(FilmController());

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('Mau tambah film?'), findsOneWidget);
    expect(find.text('TAMBAH'), findsOneWidget);

    await tester.tap(find.text('TAMBAH'));
    await tester.pumpAndSettle();
    expect(
      find.text('Form tambah film akan tersedia pada tahap berikutnya.'),
      findsOneWidget,
    );
  });
}
