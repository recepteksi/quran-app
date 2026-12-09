import 'package:quran_app/domain/update/enums/update_result_enum.dart';
import 'package:quran_app/domain/update/read_models/update_check_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/failure_copy.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// What an update check found, in words.
String updateCopy(AppLocalizations t, UpdateCheckReadModel u) =>
    switch (u.result) {
      UpdateResultEnum.none => t.updateNone,
      UpdateResultEnum.installing => t.updateInstalling(u.detail),
      UpdateResultEnum.needsPermission => t.updatePermission,
      UpdateResultEnum.blocked => t.updateBlocked,
      UpdateResultEnum.error => t.updateError(failureCopy(t, u.detail)),
    };
