// Renders a film poster safely on Web and native platforms.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class PosterFilm extends StatelessWidget {
  const PosterFilm({
    required this.path,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
    super.key,
  });

  final String? path;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final posterPath = path;
    if (posterPath == null || posterPath.isEmpty) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: DecoratedBox(
          decoration: BoxDecoration(color: colorScheme.primaryContainer),
          child: Center(
            child: Icon(
              Icons.movie_outlined,
              size: 36,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ),
      );
    }

    final image = kIsWeb
        ? Image.network(
            posterPath,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _posterPlaceholder(colorScheme),
          )
        : Image.file(
            File(posterPath),
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _posterPlaceholder(colorScheme),
          );

    return ClipRRect(borderRadius: borderRadius, child: image);
  }

  Widget _posterPlaceholder(ColorScheme colorScheme) {
    return ColoredBox(
      color: colorScheme.primaryContainer,
      child: Center(
        child: Icon(
          Icons.movie_outlined,
          size: 36,
          color: colorScheme.onPrimaryContainer,
        ),
      ),
    );
  }
}
