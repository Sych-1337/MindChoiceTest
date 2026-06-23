sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;

  @override
  String toString() => message;
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'Please check your connection and try again.']);
}

final class AuthException extends AppException {
  const AuthException([super.message = 'Your session expired. Please restart the app.']);
}

final class GenerationException extends AppException {
  const GenerationException([
    super.message = 'We could not generate your heroine right now. Please try again.',
  ]);
}

final class PersistenceException extends AppException {
  const PersistenceException([
    super.message = 'We could not save your progress. Please try again.',
  ]);
}
