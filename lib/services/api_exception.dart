/// A friendly, user-facing failure used across services.
class ApiException implements Exception {
  const ApiException(this.message, {this.isOffline = false});

  final String message;
  final bool isOffline;

  @override
  String toString() => message;

  static const offline = ApiException(
    "You're offline. Check your connection and try again.",
    isOffline: true,
  );

  static const server = ApiException(
    "The weather service is unavailable right now. Please try again shortly.",
  );
}
