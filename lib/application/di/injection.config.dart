// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:quran_app/application/background/use_cases/choose_background_use_case.dart'
    as _i504;
import 'package:quran_app/application/background/use_cases/clear_backgrounds_use_case.dart'
    as _i972;
import 'package:quran_app/application/background/use_cases/download_backgrounds_use_case.dart'
    as _i64;
import 'package:quran_app/application/background/use_cases/list_backgrounds_use_case.dart'
    as _i785;
import 'package:quran_app/application/background/use_cases/load_background_preview_use_case.dart'
    as _i686;
import 'package:quran_app/application/background/use_cases/read_background_use_case.dart'
    as _i917;
import 'package:quran_app/application/background/use_cases/update_backgrounds_use_case.dart'
    as _i779;
import 'package:quran_app/application/device/use_cases/open_auto_start_permission_use_case.dart'
    as _i307;
import 'package:quran_app/application/device/use_cases/read_auto_start_use_case.dart'
    as _i644;
import 'package:quran_app/application/device/use_cases/set_auto_start_use_case.dart'
    as _i974;
import 'package:quran_app/application/quran/use_cases/choose_passage_use_case.dart'
    as _i203;
import 'package:quran_app/application/quran/use_cases/choose_reciter_use_case.dart'
    as _i29;
import 'package:quran_app/application/quran/use_cases/choose_translation_use_case.dart'
    as _i721;
import 'package:quran_app/application/quran/use_cases/choose_whole_use_case.dart'
    as _i437;
import 'package:quran_app/application/quran/use_cases/control_reading_use_case.dart'
    as _i538;
import 'package:quran_app/application/quran/use_cases/list_translations_use_case.dart'
    as _i106;
import 'package:quran_app/application/quran/use_cases/manage_voice_use_case.dart'
    as _i290;
import 'package:quran_app/application/quran/use_cases/search_quran_use_case.dart'
    as _i340;
import 'package:quran_app/application/quran/use_cases/set_repeat_use_case.dart'
    as _i978;
import 'package:quran_app/application/quran/use_cases/set_speed_use_case.dart'
    as _i393;
import 'package:quran_app/application/quran/use_cases/set_volume_use_case.dart'
    as _i194;
import 'package:quran_app/application/quran/use_cases/start_reading_use_case.dart'
    as _i668;
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart'
    as _i1001;
import 'package:quran_app/application/settings/use_cases/choose_language_use_case.dart'
    as _i112;
import 'package:quran_app/application/settings/use_cases/read_settings_use_case.dart'
    as _i979;
import 'package:quran_app/application/settings/use_cases/set_look_use_case.dart'
    as _i650;
import 'package:quran_app/application/update/use_cases/check_update_use_case.dart'
    as _i513;
import 'package:quran_app/domain/background/interfaces/background_repository_interface.dart'
    as _i255;
import 'package:quran_app/domain/device/interfaces/auto_start_interface.dart'
    as _i351;
import 'package:quran_app/domain/device/interfaces/device_interface.dart'
    as _i849;
import 'package:quran_app/domain/quran/interfaces/quran_session_interface.dart'
    as _i10;
import 'package:quran_app/domain/settings/interfaces/settings_repository_interface.dart'
    as _i667;
import 'package:quran_app/domain/update/interfaces/update_service_interface.dart'
    as _i1041;
import 'package:quran_app/infrastructure/background/repositories/background_repository.dart'
    as _i744;
import 'package:quran_app/infrastructure/config/app_module.dart' as _i656;
import 'package:quran_app/infrastructure/config/app_storage.dart' as _i406;
import 'package:quran_app/infrastructure/device/services/auto_start_service.dart'
    as _i288;
import 'package:quran_app/infrastructure/device/services/device_service.dart'
    as _i985;
import 'package:quran_app/infrastructure/settings/repositories/settings_repository.dart'
    as _i1043;
import 'package:quran_app/infrastructure/update/services/update_service.dart'
    as _i525;
import 'package:shared_preferences/shared_preferences.dart' as _i460;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final appModule = _$AppModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => appModule.prefs,
      preResolve: true,
    );
    await gh.lazySingletonAsync<_i406.AppStorage>(
      () => appModule.storage(),
      preResolve: true,
    );
    gh.lazySingleton<_i255.BackgroundRepositoryInterface>(
      () => _i744.BackgroundRepository(
        gh<_i406.AppStorage>(),
        gh<_i460.SharedPreferences>(),
      ),
    );
    gh.lazySingleton<_i849.DeviceInterface>(() => const _i985.DeviceService());
    gh.lazySingleton<_i1041.UpdateServiceInterface>(
      () => const _i525.UpdateService(),
    );
    gh.lazySingleton<_i351.AutoStartInterface>(
      () => const _i288.AutoStartService(),
    );
    gh.factory<_i64.DownloadBackgroundsUseCase>(
      () => _i64.DownloadBackgroundsUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i785.ListBackgroundsUseCase>(
      () => _i785.ListBackgroundsUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i686.LoadBackgroundPreviewUseCase>(
      () => _i686.LoadBackgroundPreviewUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
      ),
    );
    gh.factory<_i513.CheckUpdateUseCase>(
      () => _i513.CheckUpdateUseCase(gh<_i1041.UpdateServiceInterface>()),
    );
    gh.lazySingleton<_i667.SettingsRepositoryInterface>(
      () => _i1043.SettingsRepository(gh<_i460.SharedPreferences>()),
    );
    gh.factory<_i112.ChooseLanguageUseCase>(
      () =>
          _i112.ChooseLanguageUseCase(gh<_i667.SettingsRepositoryInterface>()),
    );
    gh.factory<_i979.ReadSettingsUseCase>(
      () => _i979.ReadSettingsUseCase(gh<_i667.SettingsRepositoryInterface>()),
    );
    gh.factory<_i650.SetLookUseCase>(
      () => _i650.SetLookUseCase(gh<_i667.SettingsRepositoryInterface>()),
    );
    gh.factory<_i307.OpenAutoStartPermissionUseCase>(
      () =>
          _i307.OpenAutoStartPermissionUseCase(gh<_i351.AutoStartInterface>()),
    );
    gh.factory<_i644.ReadAutoStartUseCase>(
      () => _i644.ReadAutoStartUseCase(gh<_i351.AutoStartInterface>()),
    );
    gh.factory<_i974.SetAutoStartUseCase>(
      () => _i974.SetAutoStartUseCase(gh<_i351.AutoStartInterface>()),
    );
    gh.factory<_i504.ChooseBackgroundUseCase>(
      () => _i504.ChooseBackgroundUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i972.ClearBackgroundsUseCase>(
      () => _i972.ClearBackgroundsUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i917.ReadBackgroundUseCase>(
      () => _i917.ReadBackgroundUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i779.UpdateBackgroundsUseCase>(
      () => _i779.UpdateBackgroundsUseCase(
        gh<_i255.BackgroundRepositoryInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    await gh.lazySingletonAsync<_i10.QuranSessionInterface>(
      () => appModule.quran(
        gh<_i667.SettingsRepositoryInterface>(),
        gh<_i406.AppStorage>(),
        gh<_i849.DeviceInterface>(),
      ),
      preResolve: true,
    );
    gh.factory<_i721.ChooseTranslationUseCase>(
      () => _i721.ChooseTranslationUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i437.ChooseWholeUseCase>(
      () => _i437.ChooseWholeUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i290.ManageVoiceUseCase>(
      () => _i290.ManageVoiceUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i978.SetRepeatUseCase>(
      () => _i978.SetRepeatUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i393.SetSpeedUseCase>(
      () => _i393.SetSpeedUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i194.SetVolumeUseCase>(
      () => _i194.SetVolumeUseCase(
        gh<_i10.QuranSessionInterface>(),
        gh<_i667.SettingsRepositoryInterface>(),
      ),
    );
    gh.factory<_i203.ChoosePassageUseCase>(
      () => _i203.ChoosePassageUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i29.ChooseReciterUseCase>(
      () => _i29.ChooseReciterUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i538.ControlReadingUseCase>(
      () => _i538.ControlReadingUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i106.ListTranslationsUseCase>(
      () => _i106.ListTranslationsUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i340.SearchQuranUseCase>(
      () => _i340.SearchQuranUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i668.StartReadingUseCase>(
      () => _i668.StartReadingUseCase(gh<_i10.QuranSessionInterface>()),
    );
    gh.factory<_i1001.ReaderCubit>(
      () => _i1001.ReaderCubit(
        gh<_i10.QuranSessionInterface>(),
        gh<_i979.ReadSettingsUseCase>(),
        gh<_i668.StartReadingUseCase>(),
        gh<_i538.ControlReadingUseCase>(),
        gh<_i29.ChooseReciterUseCase>(),
        gh<_i203.ChoosePassageUseCase>(),
        gh<_i437.ChooseWholeUseCase>(),
        gh<_i290.ManageVoiceUseCase>(),
        gh<_i194.SetVolumeUseCase>(),
        gh<_i393.SetSpeedUseCase>(),
        gh<_i978.SetRepeatUseCase>(),
        gh<_i650.SetLookUseCase>(),
        gh<_i112.ChooseLanguageUseCase>(),
        gh<_i513.CheckUpdateUseCase>(),
        gh<_i644.ReadAutoStartUseCase>(),
        gh<_i974.SetAutoStartUseCase>(),
        gh<_i307.OpenAutoStartPermissionUseCase>(),
        gh<_i340.SearchQuranUseCase>(),
        gh<_i106.ListTranslationsUseCase>(),
        gh<_i721.ChooseTranslationUseCase>(),
        gh<_i785.ListBackgroundsUseCase>(),
        gh<_i686.LoadBackgroundPreviewUseCase>(),
        gh<_i504.ChooseBackgroundUseCase>(),
        gh<_i917.ReadBackgroundUseCase>(),
        gh<_i972.ClearBackgroundsUseCase>(),
        gh<_i64.DownloadBackgroundsUseCase>(),
        gh<_i779.UpdateBackgroundsUseCase>(),
      ),
    );
    return this;
  }
}

class _$AppModule extends _i656.AppModule {}
