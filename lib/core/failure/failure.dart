/// Why something could not be done, in terms the layers above can act on.
///
/// Every variant lives in this file because Dart requires a `sealed` type's
/// subtypes to share its library. A [Failure] carries a [messageKey] (a
/// `FailureMessageKey`), never a sentence: the app's words live only in the
/// ARB files.
sealed class Failure {
  const Failure(this.messageKey);

  final String messageKey;
}

/// The device's own storage could not be read or written. The app carries on
/// with what it has (defaults).
final class StorageFailure extends Failure {
  const StorageFailure(super.messageKey);
}

/// The internet or a server could not give an answer.
final class NetworkFailure extends Failure {
  const NetworkFailure(super.messageKey);
}

/// The thing asked for is not available in this build or on this platform.
final class UnavailableFailure extends Failure {
  const UnavailableFailure(super.messageKey);
}

/// Something failed that no rule expected; it was logged with its stack.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.messageKey);
}
