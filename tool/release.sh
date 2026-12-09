#!/bin/zsh
# One-command Quran release: gate, build the APK with the update link built
# in, overwrite both Drive files. Bump `version:` in pubspec.yaml first (the
# build number must rise, or phones will not install it).
#   tool/release.sh
set -euo pipefail
cd "${0:A:h}/.."
export JAVA_HOME=${JAVA_HOME:-/opt/homebrew/opt/openjdk@17}
source tool/drive_ids.env
version=$(sed -n 's/^version: //p' pubspec.yaml)
sed -i '' "s/^const String appVersion = .*/const String appVersion = '${version%%+*}';/" lib/core/constants/app_version.dart
flutter analyze
dart run tool/check_structure.dart
flutter test
flutter build apk --release \
  --dart-define=UPDATE_URL="https://drive.usercontent.google.com/download?id=$JSON_ID&export=download&confirm=t"
tool/push_drive.sh
