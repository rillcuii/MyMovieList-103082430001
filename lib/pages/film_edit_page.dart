// Edits a film using a form prefilled with its current values.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';
import '../models/film.dart';
import '../widgets/form_film_fields.dart';

class FilmEditPage extends StatefulWidget {
  const FilmEditPage({required this.film, super.key});

  final Film film;

  @override
  State<FilmEditPage> createState() => _FilmEditPageState();
}

class _FilmEditPageState extends State<FilmEditPage> {
  late final TextEditingController _judulController;
  late final TextEditingController _catatanController;
  late final RxString _genreTerpilih;
  late final RxDouble _rating;
  late final Rx<DateTime> _tglTonton;
  final RxString _judulError = ''.obs;

  @override
  void initState() {
    super.initState();
    _judulController = TextEditingController(text: widget.film.judul);
    _catatanController = TextEditingController(text: widget.film.catatan);
    _genreTerpilih = widget.film.genre.obs;
    _rating = widget.film.rating.obs;
    _tglTonton = widget.film.tglTonton.obs;
  }

  @override
  void dispose() {
    _judulController.dispose();
    _catatanController.dispose();
    _genreTerpilih.close();
    _rating.close();
    _tglTonton.close();
    _judulError.close();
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

  void _perbaruiFilm() {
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

    Get.find<FilmController>().updateFilm(
      Film(
        id: widget.film.id,
        judul: judul,
        genre: _genreTerpilih.value,
        rating: _rating.value,
        tglTonton: _tglTonton.value,
        catatan: _catatanController.text.trim(),
        posterPath: widget.film.posterPath,
      ),
    );
    Get.back<void>();
    Get.snackbar(
      'Film Diperbarui',
      '"$judul" berhasil diperbarui.',
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Film')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Perbarui informasi film',
                style: Theme.of(context).textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Obx(
                () => FormFilmFields(
                  judulController: _judulController,
                  catatanController: _catatanController,
                  judulError: _judulError.value.isEmpty
                      ? null
                      : _judulError.value,
                  genreTerpilih: _genreTerpilih.value,
                  rating: _rating.value,
                  tglTonton: _tglTonton.value,
                  onJudulChanged: _validasiJudul,
                  onGenreChanged: (genre) => _genreTerpilih.value = genre,
                  onRatingChanged: (rating) => _rating.value = rating,
                  onPilihTanggal: _pilihTanggal,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: Get.back,
                      child: const Text('BATAL'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton(
                      onPressed: _perbaruiFilm,
                      child: const Text('PERBARUI'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                'Poster yang sudah ada akan tetap dipertahankan.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
