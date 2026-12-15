import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:quran_app/application/background/use_cases/choose_background_use_case.dart';
import 'package:quran_app/application/background/use_cases/clear_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/download_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/list_backgrounds_use_case.dart';
import 'package:quran_app/application/background/use_cases/load_background_preview_use_case.dart';
import 'package:quran_app/application/background/use_cases/read_background_use_case.dart';
import 'package:quran_app/application/background/use_cases/update_backgrounds_use_case.dart';
import 'package:quran_app/application/device/use_cases/open_auto_start_permission_use_case.dart';
import 'package:quran_app/application/device/use_cases/read_auto_start_use_case.dart';
import 'package:quran_app/application/device/use_cases/set_auto_start_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_passage_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_reciter_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_translation_use_case.dart';
import 'package:quran_app/application/quran/use_cases/choose_whole_use_case.dart';
import 'package:quran_app/application/quran/use_cases/control_reading_use_case.dart';
import 'package:quran_app/application/quran/use_cases/list_translations_use_case.dart';
import 'package:quran_app/application/quran/use_cases/manage_voice_use_case.dart';
import 'package:quran_app/application/quran/use_cases/search_quran_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_repeat_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_speed_use_case.dart';
import 'package:quran_app/application/quran/use_cases/set_volume_use_case.dart';
import 'package:quran_app/application/quran/use_cases/start_reading_use_case.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/application/settings/use_cases/choose_language_use_case.dart';
import 'package:quran_app/application/settings/use_cases/read_settings_use_case.dart';
import 'package:quran_app/application/settings/use_cases/set_look_use_case.dart';
import 'package:quran_app/application/update/use_cases/check_update_use_case.dart';
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart';
import 'package:quran_app/infrastructure/background/repositories/background_repository.dart';
import 'package:quran_app/infrastructure/config/app_storage.dart';
import 'package:quran_app/infrastructure/platform/voice_files_interface.dart';
import 'package:quran_app/infrastructure/quran/services/quran_session_service.dart';
import 'package:quran_app/infrastructure/settings/repositories/settings_repository.dart';
import 'package:quran_meals/quran_meals.dart';
import 'package:quran_sync/quran_sync.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fakes.dart';

/// The app's real parts over a recording player and fake files: the
/// settings repository on a mock store, the Quran session with the real text
/// and readers, every use case, and the Cubit.
class TestApp {
  TestApp._(
    this.settings,
    this.session,
    this.player,
    this.files,
    this.update,
    this.autoStart,
    this.photos,
    this.backgrounds,
  );

  static Future<TestApp> open({
    Map<String, Object> saved = const <String, Object>{},
    VoiceFilesInterface? files,
    UpdateServiceInterface? update,
    FakeAutoStart? autoStart,
    FakePhotoFiles? photos,
    bool withText = true,
  }) async {
    SharedPreferences.setMockInitialValues(saved);
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final SettingsRepository settings = SettingsRepository(prefs);
    final FakePhotoFiles photoFiles = photos ?? FakePhotoFiles();
    final AudioCatalog catalog = realCatalog();
    final RecordingPlayer player = RecordingPlayer(catalog);
    final QuranSessionService session = QuranSessionService(
      settings,
      withText ? await QuranText.load(meals: quranMeals) : null,
      catalog,
      files,
      () async => true,
      player: player,
      divisions: await QuranDivisions.load(),
      translations: QuranTranslations(client: translationsClient()),
    );
    return TestApp._(
      settings,
      session,
      player,
      files,
      update ?? FakeUpdateService(supported: false),
      autoStart ?? FakeAutoStart(supported: false),
      photoFiles,
      BackgroundRepository(
        AppStorage(voices: files, photos: photoFiles),
        prefs,
      ),
    );
  }

  final SettingsRepository settings;
  final QuranSessionService session;
  final RecordingPlayer player;
  final VoiceFilesInterface? files;
  final UpdateServiceInterface update;
  final FakeAutoStart autoStart;
  final FakePhotoFiles photos;
  final BackgroundRepository backgrounds;

  ReaderCubit cubit() => ReaderCubit(
    session,
    ReadSettingsUseCase(settings),
    StartReadingUseCase(session),
    ControlReadingUseCase(session),
    ChooseReciterUseCase(session),
    ChoosePassageUseCase(session),
    ChooseWholeUseCase(session, settings),
    ManageVoiceUseCase(session, settings),
    SetVolumeUseCase(session, settings),
    SetSpeedUseCase(session, settings),
    SetRepeatUseCase(session, settings),
    SetLookUseCase(settings),
    ChooseLanguageUseCase(settings),
    CheckUpdateUseCase(update),
    ReadAutoStartUseCase(autoStart),
    SetAutoStartUseCase(autoStart),
    OpenAutoStartPermissionUseCase(autoStart),
    SearchQuranUseCase(session),
    ListTranslationsUseCase(session),
    ChooseTranslationUseCase(session, settings),
    ListBackgroundsUseCase(backgrounds),
    LoadBackgroundPreviewUseCase(backgrounds),
    ChooseBackgroundUseCase(backgrounds, settings),
    ReadBackgroundUseCase(backgrounds, settings),
    ClearBackgroundsUseCase(backgrounds, settings),
    DownloadBackgroundsUseCase(backgrounds),
    UpdateBackgroundsUseCase(backgrounds, settings),
  );
}

/// quran.com as the tests see it: two translations in the list; anything
/// else is a 404 (the reader keeps the bundled meal).
http.Client translationsClient() => MockClient((http.Request r) async {
  final String path = r.url.path;
  if (path.endsWith('/resources/translations')) {
    return http.Response(
      '{"translations":[{"id":52,"name":"Elmalılı Hamdi Yazır","author_name":"Elmalılı Hamdi Yazır","language_name":"turkish"},'
      '{"id":131,"name":"Dr. Mustafa Khattab, The Clear Quran","author_name":"Dr. Mustafa Khattab","language_name":"english"}]}',
      200,
      headers: <String, String>{
        'content-type': 'application/json; charset=utf-8',
      },
    );
  }
  return http.Response('', 404);
});
