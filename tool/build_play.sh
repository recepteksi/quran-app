#!/bin/zsh
# Google Play build: gate, then an app bundle without the Drive update link and
# without the install-packages permissions (android/app/src/play). The owner
# uploads the .aab in Play Console by hand. Bump `version:` first when a
# build with that number was already uploaded.
#   tool/build_play.sh
set -euo pipefail
cd "${0:A:h}/.."
export JAVA_HOME=${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}
version=$(sed -n 's/^version: //p' pubspec.yaml)
sed -i '' "s/^const String appVersion = .*/const String appVersion = '${version%%+*}';/" lib/core/constants/app_version.dart
flutter analyze
dart run tool/check_structure.dart
flutter test
out=~/Desktop/quran-upload
mkdir -p $out
# Obfuscated Dart, its symbols split out (a smaller app, harder to read back). The symbols
# stay beside the bundle: `flutter symbolize` needs them to read a crash's stack.
symbols="$out/symbols-${version}"
flutter build appbundle --release --android-project-arg=play=true \
  --obfuscate --split-debug-info="$symbols"
cp build/app/outputs/bundle/release/app-release.aab "$out/Quran-${version}.aab"
echo "Ready: $out/Quran-${version}.aab (symbols: $symbols)"
