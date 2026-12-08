import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'movies_notifier.dart';

/// The search box. The controller lives in State and is disposed.
class MovieSearchField extends StatefulWidget {
  const MovieSearchField({super.key});

  @override
  State<MovieSearchField> createState() => _MovieSearchFieldState();
}

class _MovieSearchFieldState extends State<MovieSearchField> {
  late final TextEditingController _controller = TextEditingController(
    text: context.read<MoviesNotifier>().query,
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.search,
        // read, not watch: these run on events, not during build (R18).
        onChanged: (text) =>
            context.read<MoviesNotifier>().onQueryChanged(text),
        onSubmitted: (text) => context.read<MoviesNotifier>().search(text),
        onTapOutside: (_) => FocusScope.of(context).unfocus(),
        decoration: const InputDecoration(
          hintText: 'Название фильма, от 3 букв',
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(),
          isDense: true,
        ),
      ),
    );
  }
}
