import 'package:flutter/material.dart';

/// Logo and title above the login form.
class LoginHeader extends StatelessWidget {
  const LoginHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.movie_filter, size: 64),
        const SizedBox(height: 8),
        Text(
          'Киноафиша',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}
