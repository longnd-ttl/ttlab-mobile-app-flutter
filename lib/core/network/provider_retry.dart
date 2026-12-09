import 'api_exception.dart';

/// Retries a provider whose build() failed with a transient [ApiException]
/// (timeout, no connection, 5xx) up to 3 times, after 1 s, 2 s and 4 s.
/// Any other error reaches the UI at once.
Duration? providerRetry(int retryCount, Object error) {
  if (retryCount >= 3) return null;
  if (error is! ApiException || !error.isTransient) return null;
  return Duration(seconds: 1 << retryCount);
}
