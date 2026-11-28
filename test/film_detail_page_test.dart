// Tests reactive poster updates on the film detail page.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/pages/film_detail_page.dart';

void main() {
  tearDown(Get.reset);

  testWidgets('detail poster updates when a captured poster path is saved', (
    tester,
  ) async {
    final controller = Get.put(FilmController());
    final film = Film(
      id: 'film-1',
      judul: 'Film Favorit',
      genre: 'Drama',
      rating: 8,
      tglTonton: DateTime(2026, 1, 2),
      catatan: '',
    );
    controller.tambahFilm(film);

    await tester.pumpWidget(GetMaterialApp(home: FilmDetailPage(film: film)));
    expect(find.byIcon(Icons.movie_outlined), findsOneWidget);

    controller.setPosterPath(film.id, 'blob:https://localhost/poster');
    await tester.pump();

    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as FileImage).file.path,
      'blob:https://localhost/poster',
    );
    expect(find.byIcon(Icons.movie_outlined), findsNothing);
  });
}
