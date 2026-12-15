import 'package:flutter_test/flutter_test.dart';
import 'package:quran_app/domain/background/enums/background_category_enum.dart';
import 'package:quran_app/domain/background/read_models/background_option_read_model.dart';
import 'package:quran_app/infrastructure/background/repositories/background_repository.dart';
import 'package:quran_app/infrastructure/config/app_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../helpers/fakes.dart';

/// The photo list is read from the site and kept for offline use; file
/// names become addresses beside the list; a preview is downloaded once;
/// saving keeps only the chosen photo's crops.
void main() {
  Future<(BackgroundRepository, FakePhotoFiles)> open() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final FakePhotoFiles photos = FakePhotoFiles(catalog: photoCatalog);
    return (
      BackgroundRepository(
        AppStorage(voices: null, photos: photos),
        await SharedPreferences.getInstance(),
      ),
      photos,
    );
  }

  test('the list is read online, then kept for offline use', () async {
    final (BackgroundRepository repo, FakePhotoFiles photos) = await open();
    final List<BackgroundOptionReadModel> online = await repo.catalog();
    expect(online.single.id, 'blue');
    expect(online.single.category, BackgroundCategoryEnum.mosque);
    expect(
      online.single.landscapeUrl,
      'https://prayer-times-tv.vercel.app/backgrounds/blue-l.jpg',
    );
    photos.catalog = null;
    expect((await repo.catalog()).single.id, 'blue');
  });

  test('a preview is downloaded once; saving keeps the chosen crops', () async {
    final (BackgroundRepository repo, FakePhotoFiles photos) = await open();
    final BackgroundOptionReadModel blue = (await repo.catalog()).single;
    await repo.preview(blue);
    await repo.preview(blue);
    expect(photos.downloads, 1);
    expect(await repo.save(blue), isTrue);
    expect(await repo.saved('blue'), isNotNull);
    repo.clear();
    expect(photos.files, isEmpty);
    expect(await repo.saved('blue'), isNull);
  });

  test('clear keeps the photo in use', () async {
    final (BackgroundRepository repo, FakePhotoFiles photos) = await open();
    final BackgroundOptionReadModel blue = (await repo.catalog()).single;
    await repo.save(blue);
    photos.files['other-s.jpg'] = photos.files['blue-l.jpg']!;
    repo.clear(keep: <String>{'blue'});
    expect(photos.files.keys.toSet(), <String>{'blue-l.jpg', 'blue-p.jpg'});
    expect(await repo.saved('blue'), isNotNull);
  });
}
