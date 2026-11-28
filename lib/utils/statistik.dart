// Provides statistics and favorite-film filtering for the movie catalog.
import '../models/film.dart';

double hitungRataRating(List<Film> films) {
  if (films.isEmpty) {
    return 0.0;
  }

  final totalRating = films.fold<double>(
    0.0,
    (total, film) => total + film.rating,
  );
  return ((totalRating / films.length) * 100).round() / 100;
}

String genreTerbanyak(List<Film> films) {
  if (films.isEmpty) {
    return 'Belum ada';
  }

  final jumlahPerGenre = <String, int>{};
  for (final film in films) {
    jumlahPerGenre.update(
      film.genre,
      (jumlah) => jumlah + 1,
      ifAbsent: () => 1,
    );
  }

  var genreTeratas = jumlahPerGenre.keys.first;
  var jumlahTeratas = 0;
  for (final entry in jumlahPerGenre.entries) {
    if (entry.value > jumlahTeratas) {
      genreTeratas = entry.key;
      jumlahTeratas = entry.value;
    }
  }

  return genreTeratas;
}

List<Film> filterFavorit(List<Film> films, double minRating) {
  final favorit = films.where((film) => film.rating >= minRating).toList();
  favorit.sort((a, b) => b.rating.compareTo(a.rating));
  return favorit;
}
