class Failure {
  final String message;
  const Failure([this.message = 'An unexpected error occurred']);
}

class DatabaseFailure extends Failure {
  const DatabaseFailure([super.message = 'Database operation failed']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Server operation failed']);
}

class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Cache operation failed']);
}
