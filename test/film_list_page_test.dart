// Tests reactive catalog filtering and the add-film snackbar entry point.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/pages/film_list_page.dart';
import 'package:mymovielist/widgets/kartu_film.dart';

Film buatFilm({required String id, required String genre}) {
  return Film(
    id: id,
    judul: 'Film $id',
    genre: genre,
    rating: 7.5,
    tglTonton: DateTime(2026, 1, 1),
    catatan: 'Catatan $id',
  );
}

Future<void> doubleTapFilm(WidgetTester tester, Finder filmCard) async {
  await tester.tap(filmCard);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.tap(filmCard);
  await tester.pumpAndSettle();
}

void main() {
  tearDown(() {
    Get.reset();
  });

  testWidgets('searches titles and sorts the visible film list', (
    tester,
  ) async {
    final controller = Get.put(FilmController());
    controller
      ..tambahFilm(
        Film(
          id: 'lower',
          judul: 'Film Lower',
          genre: 'Drama',
          rating: 6,
          tglTonton: DateTime(2025),
          catatan: '',
        ),
      )
      ..tambahFilm(
        Film(
          id: 'higher',
          judul: 'Film Higher',
          genre: 'Drama',
          rating: 9,
          tglTonton: DateTime(2024),
          catatan: '',
        ),
      );

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    await tester.enterText(
      find.byKey(const ValueKey('film-search-field')),
      'HIGHER',
    );
    await tester.pumpAndSettle();
    expect(find.text('Film Higher'), findsOneWidget);
    expect(find.text('Film Lower'), findsNothing);

    await tester.enterText(find.byKey(const ValueKey('film-search-field')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Urutkan film'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(CheckedPopupMenuItem<FilmSortOption>).at(1));
    await tester.pumpAndSettle();

    expect(controller.sortOption.value, FilmSortOption.rating);
    expect(find.text('Film Higher'), findsOneWidget);
    expect(find.text('Film Lower'), findsOneWidget);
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
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.byType(TextField),
      ),
      findsNWidgets(2),
    );
  });

  testWidgets('invalid title shows inline validation and error snackbar', (
    tester,
  ) async {
    Get.put(FilmController());
    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TAMBAH'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();

    expect(find.text('Judul wajib diisi minimal 2 karakter.'), findsOneWidget);
    expect(find.text('Input Tidak Valid'), findsOneWidget);
    Get.closeCurrentSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets('valid form adds a film and closes the dialog', (tester) async {
    final controller = Get.put(FilmController());
    final today = DateTime.now();
    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TAMBAH'));
    await tester.pumpAndSettle();

    final formFields = find.descendant(
      of: find.byType(AlertDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(formFields.first, 'Inception');
    await tester.enterText(formFields.last, 'Cerita menarik');
    await tester.tap(find.byType(DropdownButtonFormField<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Drama').last);
    await tester.pumpAndSettle();

    final slider = tester.widget<Slider>(find.byType(Slider));
    expect(slider.min, 0);
    expect(slider.max, 10);
    expect(slider.divisions, 20);

    await tester.tap(find.text('SIMPAN'));
    await tester.pumpAndSettle();

    expect(controller.daftarFilm, hasLength(1));
    expect(controller.daftarFilm.single.judul, 'Inception');
    expect(controller.daftarFilm.single.genre, 'Drama');
    expect(controller.daftarFilm.single.catatan, 'Cerita menarik');
    expect(controller.daftarFilm.single.rating, 5.0);
    expect(controller.daftarFilm.single.tglTonton.year, today.year);
    expect(controller.daftarFilm.single.tglTonton.month, today.month);
    expect(controller.daftarFilm.single.tglTonton.day, today.day);
    expect(find.text('Film Ditambahkan'), findsOneWidget);
    Get.closeCurrentSnackbar();
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('add form fits a 360x640 viewport', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    Get.put(FilmController());

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TAMBAH'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('BATAL closes the dialog without adding a film', (tester) async {
    final controller = Get.put(FilmController());
    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TAMBAH'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();

    expect(controller.daftarFilm, isEmpty);
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('tapping a film opens its detail page', (tester) async {
    final controller = Get.put(FilmController());
    controller.tambahFilm(buatFilm(id: 'Inception', genre: 'Sci-Fi'));

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await tester.tap(find.byType(KartuFilm));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();

    expect(find.text('Detail Film'), findsOneWidget);
    expect(find.text('Film Inception'), findsOneWidget);
    expect(find.text('Catatan Inception'), findsOneWidget);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Hero && widget.tag == 'Inception',
      ),
      findsOneWidget,
    );
  });

  testWidgets('double-tap confirms deletion and shows success snackbar', (
    tester,
  ) async {
    final controller = Get.put(FilmController());
    controller.tambahFilm(buatFilm(id: 'Inception', genre: 'Sci-Fi'));

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await doubleTapFilm(tester, find.byType(KartuFilm));

    expect(find.text('Hapus film Film Inception?'), findsOneWidget);
    expect(controller.daftarFilm, hasLength(1));

    await tester.tap(find.text('HAPUS'));
    await tester.pumpAndSettle();

    expect(controller.daftarFilm, isEmpty);
    expect(find.text('Film Dihapus'), findsOneWidget);
    Get.closeCurrentSnackbar();
    await tester.pumpAndSettle();
  });

  testWidgets('canceling delete confirmation keeps the film', (tester) async {
    final controller = Get.put(FilmController());
    controller.tambahFilm(buatFilm(id: 'Inception', genre: 'Sci-Fi'));

    await tester.pumpWidget(const GetMaterialApp(home: FilmListPage()));
    await doubleTapFilm(tester, find.byType(KartuFilm));
    await tester.tap(find.text('BATAL'));
    await tester.pumpAndSettle();

    expect(controller.daftarFilm, hasLength(1));
    expect(find.byType(AlertDialog), findsNothing);
  });
}
