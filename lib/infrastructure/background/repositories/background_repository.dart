import 'dart:convert';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:quran_app/core/base/base_repository.dart';
import 'package:quran_app/core/constants/char_constants.dart';
import 'package:quran_app/core/constants/value_constants.dart';
import 'package:quran_app/domain/background/enums/background_category_enum.dart';
import 'package:quran_app/domain/background/interfaces/background_repository_interface.dart';
import 'package:quran_app/domain/background/read_models/background_images_read_model.dart';
import 'package:quran_app/domain/background/read_models/background_option_read_model.dart';
import 'package:quran_app/infrastructure/config/app_storage.dart';
import 'package:quran_app/infrastructure/platform/photo_files_interface.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The site's background catalog ([catalogUrl], `site/backgrounds/
/// backgrounds.json`: `{"images": [{id, category, name: {tr, en}, credit,
/// preview, landscape, portrait}]}`, file names relative to the catalog).
/// Photos are added there any time, with no app update.
///
/// The catalog's text is kept in the preferences ([_catalogKey]) for offline
/// use. The catalog is the one Prayer Times uses: both apps share the photos. Previews are kept as `<id>-s.jpg`, the full-size
/// crops as `<id>-l.jpg` and `<id>-p.jpg` ([PhotoFilesInterface]); a photo
/// asked for twice at once is downloaded once ([_saving]).
@LazySingleton(as: BackgroundRepositoryInterface)
class BackgroundRepository extends BaseRepository
    implements BackgroundRepositoryInterface {
  BackgroundRepository(AppStorage storage, this._prefs)
    : _photos = storage.photos;

  static const String catalogUrl = String.fromEnvironment(
    'BACKGROUNDS_URL',
    defaultValue:
        'https://prayer-times-tv.vercel.app/backgrounds/backgrounds.json',
  );

  static const String _catalogKey = 'backgroundsCatalog';
  static const String _preview = '-s.jpg';
  static const String _landscape = '-l.jpg';
  static const String _portrait = '-p.jpg';

  final SharedPreferences _prefs;
  final PhotoFilesInterface? _photos;
  final Map<String, Future<bool>> _saving = <String, Future<bool>>{};

  @override
  Future<List<BackgroundOptionReadModel>> catalog() async {
    final PhotoFilesInterface? photos = _photos;
    final String? text = photos == null
        ? null
        : await guardOr<String?>(() => photos.text(catalogUrl), null);
    if (text != null) {
      final List<BackgroundOptionReadModel> fresh = guardSyncOr(
        () => _parse(text),
        const <BackgroundOptionReadModel>[],
      );
      if (fresh.isNotEmpty) {
        await guardOr<void>(() => _prefs.setString(_catalogKey, text), null);
        return fresh;
      }
    }
    return guardSyncOr(
      () => switch (_prefs.getString(_catalogKey)) {
        final String kept => _parse(kept),
        null => const <BackgroundOptionReadModel>[],
      },
      const <BackgroundOptionReadModel>[],
    );
  }

  static List<BackgroundOptionReadModel> _parse(String text) {
    final Uri base = Uri.parse(catalogUrl);
    final Map<Object?, Object?> json =
        jsonDecode(text) as Map<Object?, Object?>;
    String at(Object? file) => base.resolve(file! as String).toString();
    return <BackgroundOptionReadModel>[
      for (final Object? item in json['images']! as List<Object?>)
        if (item case final Map<Object?, Object?> m)
          BackgroundOptionReadModel(
            id: m['id']! as String,
            category:
                BackgroundCategoryEnum.values.asNameMap()[m['category']] ??
                BackgroundCategoryEnum.other,
            nameTr: (m['name']! as Map<Object?, Object?>)['tr']! as String,
            nameEn: (m['name']! as Map<Object?, Object?>)['en']! as String,
            credit: m['credit'] as String? ?? CharConstants.empty,
            previewUrl: at(m['preview']),
            landscapeUrl: at(m['landscape']),
            portraitUrl: at(m['portrait']),
          ),
    ];
  }

  @override
  Future<Uint8List?> preview(BackgroundOptionReadModel option) async {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return null;
    final String name = '${option.id}$_preview';
    return guardOr<Uint8List?>(() async {
      final Uint8List? kept = await photos.read(name);
      if (kept != null) return kept;
      await photos.download(option.previewUrl, name);
      return photos.read(name);
    }, null);
  }

  @override
  Future<bool> save(BackgroundOptionReadModel option) =>
      _saving[option.id] ??= _save(option).whenComplete(() {
        _saving.remove(option.id);
      });

  Future<bool> _save(BackgroundOptionReadModel option) async {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return false;
    return guardOr(() async {
      for (final (String url, String name) in <(String, String)>[
        (option.landscapeUrl, '${option.id}$_landscape'),
        (option.portraitUrl, '${option.id}$_portrait'),
      ]) {
        if (!photos.names().contains(name)) await photos.download(url, name);
      }
      return true;
    }, false);
  }

  @override
  Set<String> savedIds() => guardSyncOr(() {
    final Set<String> names = _photos?.names().toSet() ?? const <String>{};
    return <String>{
      for (final String n in names)
        if (n.endsWith(_landscape))
          if (n.substring(ValueConstants.zero, n.length - _landscape.length)
              case final String id when names.contains('$id$_portrait'))
            id,
    };
  }, const <String>{});

  @override
  Future<BackgroundImagesReadModel?> saved(String id) =>
      guardOr<BackgroundImagesReadModel?>(() async {
        final Uint8List? landscape = await _photos?.read('$id$_landscape');
        final Uint8List? portrait = await _photos?.read('$id$_portrait');
        return landscape == null || portrait == null
            ? null
            : BackgroundImagesReadModel(
                id: id,
                landscape: landscape,
                portrait: portrait,
              );
      }, null);

  @override
  void clear({Set<String> keep = const <String>{}}) => guardSyncOr<void>(() {
    final PhotoFilesInterface? photos = _photos;
    if (photos == null) return;
    final Set<String> kept = <String>{
      for (final String id in keep) ...<String>[
        '$id$_preview',
        '$id$_landscape',
        '$id$_portrait',
      ],
    };
    for (final String n in photos.names().toList()) {
      if (!kept.contains(n)) photos.delete(n);
    }
  }, null);
}
