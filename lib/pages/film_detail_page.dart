// Presents a selected film's poster and complete viewing details.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import 'kamera_page.dart';
import '../widgets/poster_film.dart';

class FilmDetailPage extends StatelessWidget {
  const FilmDetailPage({required this.film, super.key});

  final Film film;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final ratingOutOfFive = film.rating / 2;
    final date =
        '${film.tglTonton.day.toString().padLeft(2, '0')}/'
        '${film.tglTonton.month.toString().padLeft(2, '0')}/'
        '${film.tglTonton.year}';

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Film')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.to<void>(() => KameraFilmPage(film: film)),
        icon: const Icon(Icons.camera_alt_outlined),
        label: const Text('Buka Kamera'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: SizedBox(
                  width: 220,
                  height: 280,
                  child: Obx(() {
                    final films = Get.find<FilmController>().daftarFilm;
                    final index = films.indexWhere(
                      (item) => item.id == film.id,
                    );
                    final posterPath = index < 0
                        ? film.posterPath
                        : films[index].posterPath;

                    return Hero(
                      tag: film.id,
                      child: PosterFilm(
                        path: posterPath,
                        borderRadius: BorderRadius.circular(16),
                      ),
                    );
                  }),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                film.judul,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Center(
                child: Chip(
                  label: Text(film.genre),
                  backgroundColor: colorScheme.tertiaryContainer,
                  labelStyle: TextStyle(
                    color: colorScheme.onTertiaryContainer,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var index = 0; index < 5; index++)
                    Icon(
                      ratingOutOfFive >= index + 1
                          ? Icons.star_rounded
                          : ratingOutOfFive > index
                          ? Icons.star_half_rounded
                          : Icons.star_outline_rounded,
                      color: colorScheme.tertiary,
                      size: 28,
                    ),
                  const SizedBox(width: 8),
                  Text(
                    '${film.rating.toStringAsFixed(1)} / 10',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Card(
                child: ListTile(
                  leading: Icon(
                    Icons.calendar_month_outlined,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Tanggal ditonton'),
                  subtitle: Text(date),
                ),
              ),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.notes_outlined,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Catatan',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        film.catatan.isEmpty
                            ? 'Tidak ada catatan.'
                            : film.catatan,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
