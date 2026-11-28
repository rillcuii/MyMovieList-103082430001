// Tests film editing through the list's long-press interaction.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/pages/film_list_page.dart';
import 'package:mymovielist/widgets/kartu_film.dart';

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('long-press opens a prefilled edit page and updates the film', (
    tester,
  ) async {
    final controller = Get.put(FilmController());
    final film = Film(
      id: 'film-1',
      judul: 'Film Lama',
      genre: 'Action',
      rating: 7.5,
      tglTonton: DateTime(2026, 1, 2),
      catatan: 'Catatan lama',
      posterPath: 'poster-path',
    );
    controller.tambahFilm(film);

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await tester.longPress(find.byType(KartuFilm));
    await tester.pumpAndSettle();

    expect(find.text('Edit Film'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField).first).controller!.text,
      'Film Lama',
    );
    expect(
      tester.widget<TextField>(find.byType(TextField).last).controller!.text,
      'Catatan lama',
    );

    await tester.enterText(find.byType(TextField).first, 'Film Baru');
    await tester.enterText(find.byType(TextField).last, 'Catatan baru');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drama').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('PERBARUI'));
    await tester.pumpAndSettle();

    final updatedFilm = controller.daftarFilm.single;
    expect(updatedFilm.id, film.id);
    expect(updatedFilm.judul, 'Film Baru');
    expect(updatedFilm.genre, 'Drama');
    expect(updatedFilm.catatan, 'Catatan baru');
    expect(updatedFilm.rating, film.rating);
    expect(updatedFilm.posterPath, film.posterPath);
    expect(find.text('Film Diperbarui'), findsOneWidget);
    Get.closeCurrentSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets('BATAL leaves the original film unchanged', (tester) async {
    final controller = Get.put(FilmController());
    final film = Film(
      id: 'film-1',
      judul: 'Film Lama',
      genre: 'Action',
      rating: 7.5,
      tglTonton: DateTime(2026, 1, 2),
      catatan: 'Catatan lama',
    );
    controller.tambahFilm(film);

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await tester.longPress(find.byType(KartuFilm));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();

    expect(controller.daftarFilm.single.judul, 'Film Lama');
    expect(find.byType(Scaffold), findsOneWidget);
  });
}
