/// Represents an application error with a message that is safe to show
/// to the user.
class AppException implements Exception {
  const AppException(this.message);

  /// Human friendly, user facing error message.
  final String message;

  @override
  String toString() => message;
}
