// Displays a film's poster, metadata, and optional list interactions.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../models/film.dart';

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
              SizedBox(width: 82, height: 116, child: _buildPoster(context)),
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

  Widget _buildPoster(BuildContext context) {
    final path = film.posterPath;
    if (path == null || path.isEmpty) {
      return _posterPlaceholder(context);
    }

    final image = kIsWeb
        ? Image.network(
            path,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _posterPlaceholder(context),
          )
        : Image.file(
            File(path),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _posterPlaceholder(context),
          );

    return ClipRRect(borderRadius: BorderRadius.circular(8), child: image);
  }

  Widget _posterPlaceholder(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(
        Icons.movie_outlined,
        size: 36,
        color: colorScheme.onPrimaryContainer,
      ),
    );
  }
}
