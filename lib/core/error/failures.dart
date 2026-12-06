sealed class Failure implements Exception {
  final String message;
  const Failure(this.message);
  @override
  String toString() => message;
}

class InvalidInputFailure extends Failure {
  const InvalidInputFailure(super.message);
}

class DivisionByZeroFailure extends Failure {
  const DivisionByZeroFailure() : super('Division by zero');
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'No internet connection']);
}

class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Service unavailable']);
}

class RateLimitFailure extends Failure {
  const RateLimitFailure([super.message = 'Rate limited']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Not found']);
}

class ParseFailure extends Failure {
  const ParseFailure([super.message = 'Unexpected response']);
}

/// The requested historical date has no usable rate. Never replaced by today's rate.
class HistoricalRateUnavailableFailure extends Failure {
  const HistoricalRateUnavailableFailure([super.message = 'Historical rate unavailable']);
}
