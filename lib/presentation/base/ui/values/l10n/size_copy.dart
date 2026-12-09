import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// A byte count as the voices page shows it: whole megabytes, or gigabytes
/// with one decimal from a gigabyte on.
String sizeCopy(AppLocalizations t, int bytes) => bytes >= _gigabyte
    ? t.gigabytes((bytes / _gigabyte).toStringAsFixed(_decimals))
    : t.megabytes('${(bytes / _megabyte).round()}');

const int _megabyte = 1 << 20;
const int _gigabyte = 1 << 30;
const int _decimals = 1;
