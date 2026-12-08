import 'package:flutter/material.dart';

/// A poster, or a placeholder when OMDb has none ("N/A") or it fails to load.
class MoviePoster extends StatelessWidget {
  const MoviePoster({super.key, required this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    final src = url;
    final placeholder = ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(child: Icon(Icons.movie_outlined)),
    );
    if (src == null) return placeholder;
    return Image.network(
      src,
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => placeholder,
    );
  }
}
