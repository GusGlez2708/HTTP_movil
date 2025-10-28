// lib/core/utils/result.dart

import '../network/network_exceptions.dart';

// Definimos una "clase sellada" que puede ser
// un Éxito (Success) o un Fracaso (Failure).
sealed class Result<T> {}

class Success<T> extends Result<T> {
  final T data;
  Success(this.data);
}

class Failure<T> extends Result<T> {
  final NetworkException error;
  Failure(this.error);
}
