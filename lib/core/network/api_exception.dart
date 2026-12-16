/// The only error type that leaves the network layer. [message] is written for
/// the user and shown as is by the error views.
class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;

  /// HTTP status when the server answered, null for network failures.
  final int? statusCode;

  @override
  String toString() => 'ApiException(${statusCode ?? '-'}): $message';
}
