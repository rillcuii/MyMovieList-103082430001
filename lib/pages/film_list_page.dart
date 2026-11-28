// Displays the reactive film catalog, genre filters, and add-film action.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import 'film_detail_page.dart';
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
                  itemBuilder: (context, index) {
                    final film = films[index];
                    return KartuFilm(
                      film: film,
                      onTap: () =>
                          Get.to<void>(() => FilmDetailPage(film: film)),
                      onDoubleTap: () => _tampilkanKonfirmasiHapus(film),
                    );
                  },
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
        onPressed: _bukaDialogTambahFilm,
        child: const Text('TAMBAH', style: TextStyle(color: Colors.white)),
      ),
    );
  }

  void _bukaDialogTambahFilm() {
    Get.closeCurrentSnackbar();
    Get.dialog<void>(const _TambahFilmDialog());
  }

  void _tampilkanKonfirmasiHapus(Film film) {
    Get.dialog<void>(
      AlertDialog(
        title: const Text('Konfirmasi Hapus'),
        content: Text('Hapus film ${film.judul}?'),
        actions: [
          TextButton(onPressed: Get.back, child: const Text('BATAL')),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Get.find<FilmController>().hapusFilm(film.id);
              Get.back<void>();
              Get.snackbar(
                'Film Dihapus',
                '"${film.judul}" berhasil dihapus.',
                backgroundColor: Colors.redAccent,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            },
            child: const Text('HAPUS'),
          ),
        ],
      ),
    );
  }
}

class _TambahFilmDialog extends StatefulWidget {
  const _TambahFilmDialog();

  @override
  State<_TambahFilmDialog> createState() => _TambahFilmDialogState();
}

class _TambahFilmDialogState extends State<_TambahFilmDialog> {
  static const _genres = ['Action', 'Drama', 'Comedy', 'Horror', 'Sci-Fi'];

  final _judulController = TextEditingController();
  final _catatanController = TextEditingController();
  final RxString _judulError = ''.obs;
  final RxString _genreTerpilih = _genres.first.obs;
  final RxDouble _rating = 5.0.obs;
  final Rx<DateTime> _tglTonton = DateTime.now().obs;

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    _judulError.close();
    _genreTerpilih.close();
    _rating.close();
    _tglTonton.close();
    super.dispose();
  }

  void _validasiJudul(String value) {
    _judulError.value = value.trim().length < 2
        ? 'Judul wajib diisi minimal 2 karakter.'
        : '';
  }

  Future<void> _pilihTanggal() async {
    final tanggal = await showDatePicker(
      context: context,
      initialDate: _tglTonton.value,
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
    );
    if (tanggal != null) {
      _tglTonton.value = tanggal;
    }
  }

  void _simpanFilm() {
    final judul = _judulController.text.trim();
    _validasiJudul(judul);
    if (judul.length < 2) {
      Get.snackbar(
        'Input Tidak Valid',
        'Judul harus berisi minimal 2 karakter.',
        backgroundColor: Colors.amber.shade800,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    Get.find<FilmController>().tambahFilm(
      Film(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        judul: judul,
        genre: _genreTerpilih.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
      ),
    );

    Get.back<void>();
    Get.snackbar(
      'Film Ditambahkan',
      '"$judul" berhasil ditambahkan.',
      backgroundColor: Colors.green,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Tambah Film'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Obx(
            () => TextField(
              controller: _judulController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              onChanged: _validasiJudul,
              decoration: InputDecoration(
                labelText: 'Judul',
                prefixIcon: const Icon(Icons.movie_outlined),
                errorText: _judulError.value.isEmpty ? null : _judulError.value,
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _catatanController,
            maxLines: 3,
            decoration: const InputDecoration(
              labelText: 'Catatan',
              prefixIcon: Icon(Icons.notes_outlined),
              alignLabelWithHint: true,
            ),
          ),
          const SizedBox(height: 12),
          Obx(
            () => DropdownButtonFormField<String>(
              initialValue: _genreTerpilih.value,
              decoration: const InputDecoration(
                labelText: 'Genre',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: [
                for (final genre in _genres)
                  DropdownMenuItem(value: genre, child: Text(genre)),
              ],
              onChanged: (genre) {
                if (genre != null) {
                  _genreTerpilih.value = genre;
                }
              },
            ),
          ),
          const SizedBox(height: 8),
          Obx(
            () => Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Rating: ${_rating.value.toStringAsFixed(1)}'),
                Slider(
                  value: _rating.value,
                  min: 0,
                  max: 10,
                  divisions: 20,
                  label: _rating.value.toStringAsFixed(1),
                  onChanged: (rating) => _rating.value = rating,
                ),
              ],
            ),
          ),
          Obx(
            () => OutlinedButton.icon(
              onPressed: _pilihTanggal,
              icon: const Icon(Icons.calendar_today_outlined),
              label: Text('Tanggal: ${_formatTanggal(_tglTonton.value)}'),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: Get.back, child: const Text('BATAL')),
        FilledButton(onPressed: _simpanFilm, child: const Text('SIMPAN')),
      ],
    );
  }

  String _formatTanggal(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
