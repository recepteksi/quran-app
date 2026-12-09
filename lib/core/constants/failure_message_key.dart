/// The stable keys a `Failure` carries; the presentation edge turns each into
/// words from the ARB files.
abstract final class FailureMessageKey {
  static const String storage = 'failure_storage';
  static const String network = 'failure_network';
  static const String updateNotConfigured = 'failure_update_not_configured';
  static const String unexpected = 'failure_unexpected';
}
