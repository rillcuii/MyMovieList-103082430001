// Tests reactive film catalog operations.
import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/controllers/film_controller.dart';
import 'package:mymovielist/models/film.dart';

Film buatFilm({
  required String id,
  String? judul,
  String genre = 'Drama',
  double rating = 7.0,
  DateTime? tglTonton,
  String? posterPath,
}) {
  return Film(
    id: id,
    judul: judul ?? 'Film $id',
    genre: genre,
    rating: rating,
    tglTonton: tglTonton ?? DateTime(2026, 1, 1),
    catatan: 'Catatan $id',
    posterPath: posterPath,
  );
}

void main() {
  group('FilmController', () {
    late FilmController controller;

    setUp(() {
      controller = FilmController();
    });

    test('starts with an empty catalog', () {
      expect(controller.daftarFilm, isEmpty);
      expect(controller.filterGenre.value, isEmpty);
      expect(controller.searchQuery.value, isEmpty);
    });

    test('adds, updates, and deletes films by id', () {
      controller.tambahFilm(buatFilm(id: '1'));
      controller.updateFilm(
        buatFilm(id: '1', judul: 'Updated title', rating: 9.0),
      );

      expect(controller.daftarFilm.single.judul, 'Updated title');
      expect(controller.daftarFilm.single.rating, 9.0);

      controller.hapusFilm('1');
      expect(controller.daftarFilm, isEmpty);
    });

    test('throws when updating or deleting an unknown film', () {
      final film = buatFilm(id: 'missing');

      expect(() => controller.updateFilm(film), throwsArgumentError);
      expect(() => controller.hapusFilm('missing'), throwsArgumentError);
    });

    test('updates poster path and preserves the other film data', () {
      controller.tambahFilm(buatFilm(id: '1'));
      controller.setPosterPath('1', 'poster.png');

      expect(controller.daftarFilm.single.posterPath, 'poster.png');
      expect(controller.daftarFilm.single.judul, 'Film 1');
    });

    test('filters by genre and returns all films when filter is cleared', () {
      controller
        ..tambahFilm(buatFilm(id: '1', genre: 'Drama'))
        ..tambahFilm(buatFilm(id: '2', genre: 'Action'));

      controller.gantiFilter('Action');
      expect(controller.daftarFilmTerfilter.map((film) => film.id), ['2']);

      controller.gantiFilter('');
      expect(controller.daftarFilmTerfilter, hasLength(2));
    });

    test('searches titles case-insensitively alongside the genre filter', () {
      controller
        ..tambahFilm(buatFilm(id: 'inception', judul: 'Inception'))
        ..tambahFilm(
          buatFilm(id: 'interstellar', judul: 'Interstellar', genre: 'Sci-Fi'),
        )
        ..cariFilm('CEPTION');

      expect(controller.daftarFilmTerfilter.map((film) => film.id), [
        'inception',
      ]);

      controller
        ..gantiFilter('Sci-Fi')
        ..cariFilm('');
      expect(controller.daftarFilmTerfilter.map((film) => film.id), [
        'interstellar',
      ]);
    });

    test('sorts films by newest date, highest rating, and title', () {
      controller
        ..tambahFilm(
          buatFilm(
            id: 'zeta',
            judul: 'Zeta',
            rating: 7,
            tglTonton: DateTime(2025),
          ),
        )
        ..tambahFilm(
          buatFilm(
            id: 'alpha',
            judul: 'Alpha',
            rating: 9,
            tglTonton: DateTime(2024),
          ),
        )
        ..tambahFilm(
          buatFilm(
            id: 'beta',
            judul: 'Beta',
            rating: 8,
            tglTonton: DateTime(2026),
          ),
        );

      expect(controller.daftarFilmTerfilter.map((film) => film.id), [
        'beta',
        'zeta',
        'alpha',
      ]);

      controller.gantiUrutan(FilmSortOption.rating);
      expect(controller.daftarFilmTerfilter.map((film) => film.id), [
        'alpha',
        'beta',
        'zeta',
      ]);

      controller.gantiUrutan(FilmSortOption.judul);
      expect(controller.daftarFilmTerfilter.map((film) => film.id), [
        'alpha',
        'beta',
        'zeta',
      ]);
    });

    test('returns up to three films newest first', () {
      controller
        ..tambahFilm(buatFilm(id: 'old', tglTonton: DateTime(2024, 1, 1)))
        ..tambahFilm(buatFilm(id: 'newest', tglTonton: DateTime(2026, 1, 1)))
        ..tambahFilm(buatFilm(id: 'middle', tglTonton: DateTime(2025, 1, 1)))
        ..tambahFilm(buatFilm(id: 'oldest', tglTonton: DateTime(2023, 1, 1)));

      expect(controller.filmTerbaru.map((film) => film.id), [
        'newest',
        'middle',
        'old',
      ]);
    });
  });
}
