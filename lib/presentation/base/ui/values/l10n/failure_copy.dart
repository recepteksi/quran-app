import 'package:quran_app/core/constants/failure_message_key.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// The words for a failure's message key (a `FailureMessageKey`); an
/// unknown key (a detail from the Android updater) is shown as it is.
String failureCopy(AppLocalizations t, String key) => switch (key) {
  FailureMessageKey.network => t.failureNetwork,
  FailureMessageKey.storage => t.failureStorage,
  FailureMessageKey.updateNotConfigured => t.failureUpdateNotConfigured,
  FailureMessageKey.unexpected => t.failureUnexpected,
  _ => key,
};
