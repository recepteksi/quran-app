#!/usr/bin/env bash
# Prints quran-update.json for an APK: version, its Drive download link, its
# SHA-256 (the Android updater refuses a file that does not match) and size.
# Runs on macOS and on Linux (the release workflow).
#   tool/write_manifest.sh <apk> [apk-drive-id]
set -euo pipefail
apk=$1
id=${2:-APK_ID_AFTER_UPLOAD}
aapt2=$(ls -d "${ANDROID_HOME:-$HOME/Library/Android/sdk}"/build-tools/*/aapt2 | sort -V | tail -1)
badging=$("$aapt2" dump badging "$apk")
cat <<JSON
{
  "versionCode": $(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<< "$badging" | head -1),
  "versionName": "$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$badging" | head -1)",
  "apk": "https://drive.usercontent.google.com/download?id=$id&export=download&confirm=t",
  "sha256": "$(shasum -a 256 "$apk" | cut -d' ' -f1)",
  "size": $(wc -c < "$apk" | tr -d ' '),
  "date": "$(date +%Y-%m-%d)"
}
JSON
