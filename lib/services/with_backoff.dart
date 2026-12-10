import 'ai_service.dart';

Future<T> withBackoff<T>(
  Future<T> Function() task, {
  int retries = 3,
  Duration initialDelay = const Duration(seconds: 1),
}) async {
  var delay = initialDelay;
  for (var attempt = 0;; attempt++) {
    try {
      return await task();
    } on RateLimitException {
      if (attempt >= retries) rethrow;
      await Future<void>.delayed(delay);
      delay *= 2;
    }
  }
}
