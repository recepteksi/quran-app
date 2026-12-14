import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_guard.dart';
import 'package:quran_app/domain/device/interfaces/device_interface.dart';
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart';
import 'package:quran_app/domain/quran/rules/quran_rules.dart';
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart';
import 'package:quran_app/infrastructure/config/app_storage.dart';
import 'package:quran_app/infrastructure/platform/photo_files_interface.dart';
import 'package:quran_app/infrastructure/platform/platform_photo_files.dart';
import 'package:quran_app/infrastructure/platform/platform_voice_files.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';
import 'package:quran_app/infrastructure/quran/services/quran_session_service.dart';
import 'package:quran_meals/quran_meals.dart';
import 'package:quran_sync/quran_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Registrations that are values rather than classes, opened once before
/// the app runs: the key-value store, the voice and photo folders and the
/// Quran session.
///
/// The session gets the text (with the offline meals) and the readers' list loaded here; a part that
/// cannot load leaves the app working without it (no text: a message; no
/// readers: text only; no voice folder: streaming only). The web always
/// streams; a device streams only while online.
@module
abstract class AppModule with BaseGuard {
  @preResolve
  Future<SharedPreferences> get prefs => SharedPreferences.getInstance();

  @preResolve
  @lazySingleton
  Future<AppStorage> storage() async => AppStorage(
    voices: await guardOr<VoiceFilesInterface?>(PlatformVoiceFiles.open, null),
    photos: await guardOr<PhotoFilesInterface?>(PlatformPhotoFiles.open, null),
  );

  @preResolve
  @lazySingleton
  Future<QuranSessionInterface> quran(
    SettingsRepositoryInterface settings,
    AppStorage storage,
    DeviceInterface device,
  ) async => QuranSessionService(
    settings,
    await guardOr<QuranText?>(() => QuranText.load(meals: quranMeals), null),
    (await guardOr(
      () => AudioCatalog.load(QuranSessionService.audioDir),
      AudioCatalog.empty,
    )).withReciters(QuranCom.reciters(except: QuranRules.ownCopies)),
    storage.voices,
    () async => kIsWeb || await device.isOnline(),
    divisions: await guardOr<QuranDivisions?>(QuranDivisions.load, null),
  );
}
