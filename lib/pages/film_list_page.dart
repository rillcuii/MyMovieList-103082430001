// Displays the reactive film catalog, genre filters, and add-film action.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../widgets/chip_filter.dart';
import '../widgets/kartu_film.dart';

class FilmListPage extends StatelessWidget {
  const FilmListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tampilkanSnackbarTambah,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Film'),
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
              child: Text(
                'Daftar Film',
                style: Theme.of(context).textTheme.headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 16, bottom: 8),
              child: ChipFilter(),
            ),
            Expanded(
              child: Obx(() {
                final films = controller.daftarFilmTerfilter;
                if (films.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.movie_filter_outlined,
                            size: 56,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(height: 12),
                          Text(
                            controller.daftarFilm.isEmpty
                                ? 'Belum ada film di daftar.'
                                : 'Tidak ada film untuk filter ini.',
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          const Text('Tekan Tambah Film untuk mulai mencatat.'),
                        ],
                      ),
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 4, 12, 88),
                  itemCount: films.length,
                  itemBuilder: (context, index) =>
                      KartuFilm(film: films[index]),
                );
              }),
            ),
          ],
        ),
      ),
    );
  }

  void _tampilkanSnackbarTambah() {
    Get.snackbar(
      'Tambah Film',
      'Mau tambah film?',
      snackPosition: SnackPosition.BOTTOM,
      duration: const Duration(seconds: 5),
      mainButton: TextButton(
        onPressed: _tampilkanInfoForm,
        child: const Text('TAMBAH', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _tampilkanInfoForm() {
    Get.closeCurrentSnackbar();
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Tambah Film'),
        content: const Text(
          'Form tambah film akan tersedia pada tahap berikutnya.',
        ),
        actions: [TextButton(onPressed: Get.back, child: const Text('TUTUP'))],
      ),
    );
  }
}
