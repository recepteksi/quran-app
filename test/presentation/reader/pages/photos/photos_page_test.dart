import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quran_app/application/reader/cubit/reader/reader_cubit.dart';
import 'package:quran_app/presentation/quran_app.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/reader_menu.dart';
import '../../../../helpers/screens.dart';
import '../../../../helpers/test_app.dart';

/// The photo page on the screens the app is made for (the car first,
/// Size(1024, 600)): settings → "Fotoğraf"
/// shows the site's photos with their previews; choosing one downloads it
/// and puts it behind the reading; "No photo" takes it away; deleting the
/// downloads empties the folder. A failed download says so and keeps the
/// background as it was. Any overflow fails the test.
void main() {
  for (final MapEntry<String, Size> screen in screens.entries) {
    testWidgets('photos: ${screen.key}', (WidgetTester tester) async {
      tester.view
        ..physicalSize = screen.value
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final FakePhotoFiles photos = FakePhotoFiles(catalog: photoCatalog);
      final TestApp app = (await tester.runAsync(
        () => TestApp.open(
          saved: <String, Object>{'lang': 'tr', 'reciter': 'bicer'},
          photos: photos,
        ),
      ))!;
      final ReaderCubit cubit = app.cubit();
      await tester.runAsync(cubit.start);
      await tester.pumpWidget(
        BlocProvider<ReaderCubit>.value(value: cubit, child: const QuranApp()),
      );
      await tester.pump();

      await openReaderMenu(tester);
      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(
        find.text('Fotoğraf'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotoğraf'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();

      expect(find.text('Fotoğraf zemin'), findsOneWidget);
      expect(find.text('Camiler'), findsOneWidget);
      expect(photos.files.keys.toSet(), <String>{
        'blue-s.jpg',
        'blue-l.jpg',
        'blue-p.jpg',
      }, reason: 'every photo is downloaded as the page opens');
      expect(find.textContaining('hepsi bu cihazda'), findsOneWidget);

      await tester.ensureVisible(find.text('Mavi Cami'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Mavi Cami'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(app.settings.read().photo, 'blue');
      expect(photos.files.keys.toSet(), <String>{
        'blue-s.jpg',
        'blue-l.jpg',
        'blue-p.jpg',
      });
      expect((cubit.state as ReaderReadyState).photo?.id, 'blue');

      await tester.scrollUntilVisible(
        find.text('Fotoğraf yok'),
        -100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Fotoğraf yok'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(app.settings.read().photo, isEmpty);
      expect((cubit.state as ReaderReadyState).photo, isNull);

      await tester.scrollUntilVisible(
        find.text('İndirilen zeminleri sil'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('İndirilen zeminleri sil'));
      await tester.runAsync(() => Future<void>.delayed(Duration.zero));
      await tester.pumpAndSettle();
      expect(photos.files, isEmpty);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.runAsync(cubit.close);
    });
  }

  testWidgets('photos: a failed download keeps the background', (
    WidgetTester tester,
  ) async {
    final FakePhotoFiles photos = FakePhotoFiles(
      catalog: photoCatalog,
      failing: <String>{
        'https://prayer-times-tv.vercel.app/backgrounds/blue-l.jpg',
      },
    );
    final TestApp app = (await tester.runAsync(
      () => TestApp.open(
        saved: <String, Object>{'lang': 'tr', 'reciter': 'bicer'},
        photos: photos,
      ),
    ))!;
    final ReaderCubit cubit = app.cubit();
    await tester.runAsync(cubit.start);
    await tester.runAsync(cubit.openPhotos);
    final ReaderReadyState s = cubit.state as ReaderReadyState;
    await tester.runAsync(() => cubit.choosePhoto(s.photoChoices.single));
    final ReaderReadyState after = cubit.state as ReaderReadyState;
    expect(after.photo, isNull);
    expect(after.photoFailed, 'blue');
    expect(app.settings.read().photo, isEmpty);
    expect(photos.files.keys, <String>['blue-s.jpg']);
    await tester.runAsync(cubit.close);
  });
}
