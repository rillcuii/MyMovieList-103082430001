// Manages reactive film data and catalog filtering.
import 'package:get/get.dart';

import '../models/film.dart';

class FilmController extends GetxController {
  final RxList<Film> daftarFilm = <Film>[].obs;
  final RxString filterGenre = ''.obs;

  List<Film> get daftarFilmTerfilter {
    final genre = filterGenre.value;
    if (genre.isEmpty) {
      return daftarFilm.toList();
    }

    return daftarFilm.where((film) => film.genre == genre).toList();
  }

  List<Film> get filmTerbaru {
    final films = daftarFilm.toList()
      ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
    return films.take(3).toList();
  }

  void tambahFilm(Film film) {
    daftarFilm.add(film);
  }

  void updateFilm(Film film) {
    final index = daftarFilm.indexWhere((item) => item.id == film.id);
    if (index == -1) {
      throw ArgumentError.value(film.id, 'film.id', 'Film tidak ditemukan.');
    }

    daftarFilm[index] = film;
  }

  void hapusFilm(String id) {
    final index = daftarFilm.indexWhere((film) => film.id == id);
    if (index == -1) {
      throw ArgumentError.value(id, 'id', 'Film tidak ditemukan.');
    }

    daftarFilm.removeAt(index);
  }

  void setPosterPath(String id, String? path) {
    final index = daftarFilm.indexWhere((film) => film.id == id);
    if (index == -1) {
      throw ArgumentError.value(id, 'id', 'Film tidak ditemukan.');
    }

    final film = daftarFilm[index];
    daftarFilm[index] = Film(
      id: film.id,
      judul: film.judul,
      genre: film.genre,
      rating: film.rating,
      tglTonton: film.tglTonton,
      catatan: film.catatan,
      posterPath: path,
    );
  }

  void gantiFilter(String genre) {
    filterGenre.value = genre;
  }
}
