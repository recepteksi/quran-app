import 'package:quran_app/domain/background/read_models/background_download_read_model.dart';
import 'package:quran_app/presentation/base/ui/values/l10n/generated/app_localizations.dart';

/// How far the download of all photos is, in words.
String photoDownloadCopy(AppLocalizations t, BackgroundDownloadReadModel d) {
  if (d.running) return t.photosDownloading(d.done, d.total);
  return d.partly ? t.photosPartly(d.done, d.total) : t.photosReady(d.total);
}
