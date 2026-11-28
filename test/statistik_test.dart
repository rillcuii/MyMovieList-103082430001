// Tests the movie catalog statistics and favorite-film filtering functions.
import 'package:flutter_test/flutter_test.dart';
import 'package:mymovielist/models/film.dart';
import 'package:mymovielist/utils/statistik.dart';

Film buatFilm({
  required String id,
  required String genre,
  required double rating,
}) {
  return Film(
    id: id,
    judul: 'Film $id',
    genre: genre,
    rating: rating,
    tglTonton: DateTime(2026, 1, 1),
    catatan: '',
  );
}

void main() {
  group('hitungRataRating', () {
    test('returns zero for an empty list', () {
      expect(hitungRataRating([]), 0.0);
    });

    test('returns the rating for a single film', () {
      final films = [buatFilm(id: '1', genre: 'Drama', rating: 8.5)];

      expect(hitungRataRating(films), 8.5);
    });

    test('rounds the average to two decimal places', () {
      final films = [
        buatFilm(id: '1', genre: 'Drama', rating: 7.25),
        buatFilm(id: '2', genre: 'Action', rating: 8.0),
      ];

      expect(hitungRataRating(films), 7.63);
    });
  });

  group('genreTerbanyak', () {
    test('returns the empty-state label for an empty list', () {
      expect(genreTerbanyak([]), 'Belum ada');
    });

    test('returns the most frequent genre', () {
      final films = [
        buatFilm(id: '1', genre: 'Drama', rating: 7.0),
        buatFilm(id: '2', genre: 'Action', rating: 8.0),
        buatFilm(id: '3', genre: 'Drama', rating: 9.0),
      ];

      expect(genreTerbanyak(films), 'Drama');
    });

    test('keeps the first-seen genre when counts are tied', () {
      final films = [
        buatFilm(id: '1', genre: 'Action', rating: 7.0),
        buatFilm(id: '2', genre: 'Drama', rating: 8.0),
      ];

      expect(genreTerbanyak(films), 'Action');
    });
  });

  group('filterFavorit', () {
    test(
      'includes the minimum rating and sorts descending without mutating input',
      () {
        final films = [
          buatFilm(id: '1', genre: 'Drama', rating: 7.0),
          buatFilm(id: '2', genre: 'Action', rating: 9.5),
          buatFilm(id: '3', genre: 'Comedy', rating: 8.0),
        ];

        final favorites = filterFavorit(films, 8.0);

        expect(favorites.map((film) => film.id), ['2', '3']);
        expect(films.map((film) => film.id), ['1', '2', '3']);
      },
    );

    test('returns an empty list when no films meet the minimum rating', () {
      final films = [buatFilm(id: '1', genre: 'Drama', rating: 5.0)];

      expect(filterFavorit(films, 8.0), isEmpty);
    });
  });
}
