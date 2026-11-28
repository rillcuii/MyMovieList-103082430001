// Displays a film's poster, metadata, and optional list interactions.
import 'package:flutter/material.dart';

import '../models/film.dart';
import 'poster_film.dart';

class KartuFilm extends StatelessWidget {
  const KartuFilm({
    required this.film,
    this.onTap,
    this.onLongPress,
    this.onDoubleTap,
    super.key,
  });

  final Film film;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final date =
        '${film.tglTonton.day.toString().padLeft(2, '0')}/'
        '${film.tglTonton.month.toString().padLeft(2, '0')}/'
        '${film.tglTonton.year}';

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        onDoubleTap: onDoubleTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              SizedBox(
                width: 82,
                height: 116,
                child: Hero(
                  tag: film.id,
                  child: PosterFilm(path: film.posterPath),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      film.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      film.genre,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodyMedium
                          ?.copyWith(color: colorScheme.secondary),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Icon(
                          Icons.star_rounded,
                          size: 18,
                          color: colorScheme.tertiary,
                        ),
                        const SizedBox(width: 4),
                        Text(film.rating.toStringAsFixed(1)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Ditonton $date',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
