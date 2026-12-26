/// Typed application exceptions for clean error handling across layers.
sealed class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ValidationException extends AppException {
  const ValidationException(super.message);
}

class DatabaseException extends AppException {
  const DatabaseException(super.message, [this.cause]);

  final Object? cause;
}

class NotFoundException extends AppException {
  const NotFoundException(super.message);
}

class DuplicateSelectionException extends AppException {
  DuplicateSelectionException(this.duplicateNumbers)
    : super('Numbers already saved: ${duplicateNumbers.join(', ')}');

  final List<int> duplicateNumbers;
}

class UndoWindowExpiredException extends AppException {
  const UndoWindowExpiredException()
    : super('Locked: entries can only be undone within 18 hours of saving.');
}
