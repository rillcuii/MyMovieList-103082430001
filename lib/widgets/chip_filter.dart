// Provides reactive genre chips for filtering the film catalog.
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/film_controller.dart';

class ChipFilter extends StatelessWidget {
  const ChipFilter({super.key});

  static const _genres = [
    'Semua',
    'Action',
    'Drama',
    'Comedy',
    'Horror',
    'Sci-Fi',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<FilmController>();
    final colorScheme = Theme.of(context).colorScheme;

    return Obx(() {
      final selectedGenre = controller.filterGenre.value;

      return SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            for (final genre in _genres)
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(genre),
                  selected: selectedGenre == (genre == 'Semua' ? '' : genre),
                  selectedColor: colorScheme.primary,
                  labelStyle: TextStyle(
                    color: selectedGenre == (genre == 'Semua' ? '' : genre)
                        ? colorScheme.onPrimary
                        : colorScheme.onSurface,
                  ),
                  showCheckmark: false,
                  onSelected: (selected) {
                    if (selected) {
                      controller.gantiFilter(genre == 'Semua' ? '' : genre);
                    }
                  },
                ),
              ),
          ],
        ),
      );
    });
  }
}
