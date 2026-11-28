// Reuses the film title, notes, genre, rating, and date input fields.
import 'package:flutter/material.dart';

class FormFilmFields extends StatelessWidget {
  const FormFilmFields({
    required this.judulController,
    required this.catatanController,
    required this.judulError,
    required this.genreTerpilih,
    required this.rating,
    required this.tglTonton,
    required this.onJudulChanged,
    required this.onGenreChanged,
    required this.onRatingChanged,
    required this.onPilihTanggal,
    this.autofocusJudul = false,
    super.key,
  });

  static const genres = ['Action', 'Drama', 'Comedy', 'Horror', 'Sci-Fi'];

  final TextEditingController judulController;
  final TextEditingController catatanController;
  final String? judulError;
  final String genreTerpilih;
  final double rating;
  final DateTime tglTonton;
  final ValueChanged<String> onJudulChanged;
  final ValueChanged<String> onGenreChanged;
  final ValueChanged<double> onRatingChanged;
  final VoidCallback onPilihTanggal;
  final bool autofocusJudul;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: judulController,
          autofocus: autofocusJudul,
          textCapitalization: TextCapitalization.sentences,
          onChanged: onJudulChanged,
          decoration: InputDecoration(
            labelText: 'Judul',
            prefixIcon: const Icon(Icons.movie_outlined),
            errorText: judulError,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: catatanController,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Catatan',
            prefixIcon: Icon(Icons.notes_outlined),
            alignLabelWithHint: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: genreTerpilih,
          decoration: const InputDecoration(
            labelText: 'Genre',
            prefixIcon: Icon(Icons.category_outlined),
            border: OutlineInputBorder(),
          ),
          items: [
            for (final genre in genres)
              DropdownMenuItem(value: genre, child: Text(genre)),
          ],
          onChanged: (genre) {
            if (genre != null) {
              onGenreChanged(genre);
            }
          },
        ),
        const SizedBox(height: 8),
        Text('Rating: ${rating.toStringAsFixed(1)}'),
        Slider(
          value: rating,
          min: 0,
          max: 10,
          divisions: 20,
          label: rating.toStringAsFixed(1),
          onChanged: onRatingChanged,
        ),
        OutlinedButton.icon(
          onPressed: onPilihTanggal,
          icon: const Icon(Icons.calendar_today_outlined),
          label: Text('Tanggal: ${_formatTanggal(tglTonton)}'),
        ),
      ],
    );
  }

  String _formatTanggal(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/'
        '${date.year}';
  }
}
