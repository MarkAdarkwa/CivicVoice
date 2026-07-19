sealed class Failure {
  final String message;
  const Failure(this.message);
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class LocationFailure extends Failure {
  const LocationFailure(super.message);
}

class CameraFailure extends Failure {
  const CameraFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}
