import 'dart:io';

/// The native wiring a build cannot lose: the signing key, shared with Prayer
/// Times TV (updates install only over the same key), the permission the
/// self-update needs, and the name an older choice to open is kept under. The key files exist only on the owner's Mac: CI (`CI` set) signs
/// from secrets and checks the signature itself (.github/workflows/release.yml).
List<String> nativeRules() => <String>[
  for (final String path in <String>[
    '../prayer-times-tv/android/prayer-times-release.jks',
    '../prayer-times-tv/android/key.properties',
  ])
    if (Platform.environment['CI'] == null && !File(path).existsSync())
      '$path  missing — updates only install over the same key',
  ..._manifest(),
];

List<String> _manifest() {
  final File file = File('android/app/src/main/AndroidManifest.xml');
  if (!file.existsSync()) {
    return <String>['${file.path}  missing'];
  }
  final String text = file.readAsStringSync();
  return <String>[
    for (final String needed in <String>[
      'android.permission.REQUEST_INSTALL_PACKAGES',
      'quran_autostart/enabled',
    ])
      if (!text.contains(needed))
        '${file.path}  lost $needed — the app must update itself and '
            'keep the choice to open when the car starts',
  ];
}
