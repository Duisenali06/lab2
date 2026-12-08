import '../api/api_exception.dart';

/// What a screen shows while data is loading (R17, R21).
///
/// Sealed: a `switch` in build must handle every case, so a screen can never
/// forget the error state. "Empty" is [Loaded] with an empty list.
sealed class LoadState<T> {
  const LoadState();
}

final class Loading<T> extends LoadState<T> {
  const Loading();
}

final class Failed<T> extends LoadState<T> {
  const Failed(this.error);

  final ApiException error;
}

final class Loaded<T> extends LoadState<T> {
  const Loaded(this.data);

  final T data;
}
