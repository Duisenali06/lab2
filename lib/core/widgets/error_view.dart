import 'package:flutter/material.dart';

import '../api/api_exception.dart';

/// State 2 of 4: an error with Retry.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});

  final ApiException error;
  final VoidCallback onRetry;

  /// Exhaustive switch, no `default` (R6): a new ApiException subclass
  /// does not compile until it gets its own message here.
  static String messageFor(ApiException error) => switch (error) {
    NoConnectionException() => 'Нет подключения к интернету',
    UnauthorizedException() => 'Нет доступа: проверьте ключ или войдите снова',
    NotFoundException() => 'Ничего не найдено',
    RequestException(:final message) => message,
    ServerException(:final statusCode) => 'Ошибка сервера ($statusCode)',
    BadResponseException() => 'Сервер ответил непонятно',
  };

  static IconData iconFor(ApiException error) => switch (error) {
    NoConnectionException() => Icons.wifi_off,
    UnauthorizedException() => Icons.lock_outline,
    NotFoundException() => Icons.search_off,
    RequestException() || BadResponseException() => Icons.error_outline,
    ServerException() => Icons.cloud_off,
  };

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(iconFor(error), size: 48),
            const SizedBox(height: 12),
            Text(messageFor(error), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Повторить'),
            ),
          ],
        ),
      ),
    );
  }
}
