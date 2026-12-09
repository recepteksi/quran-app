#!/bin/zsh
# Overwrites the Quran APK and quran-update.json on the owner's Drive in place
# (ids and links stay), like the TV app's tool/push_drive.sh, whose service
# account sign-in it reuses. The two file ids live in tool/drive_ids.env:
#   APK_ID=…   JSON_ID=…
# The owner uploads both files once by hand (the service account cannot create
# files); every later release only overwrites them.
#   tool/push_drive.sh [path/to/app-release.apk]
set -euo pipefail
cd "${0:A:h}/.."
source tool/drive_ids.env
TV=../prayer-times-tv
SA_KEY=${DRIVE_SA_KEY:-$HOME/.config/prayer-times-tv/drive-sa.json}
source <(sed -n '/^b64url()/p;/^sa_token() {/,/^}/p' $TV/tool/push_drive.sh)
token=$(sa_token)

apk=${1:-build/app/outputs/flutter-apk/app-release.apk}
[[ -f $apk ]] || { echo "APK not found: $apk" >&2; exit 1; }
aapt2=$(ls -d ~/Library/Android/sdk/build-tools/*/aapt2 | tail -1)
badging=$($aapt2 dump badging "$apk")
code=$(sed -n "s/.*versionCode='\([0-9]*\)'.*/\1/p" <<< "$badging" | head -1)
name=$(sed -n "s/.*versionName='\([^']*\)'.*/\1/p" <<< "$badging" | head -1)
manifest=$(mktemp)
tool/write_manifest.sh "$apk" "$APK_ID" > "$manifest"

echo "Publishing Quran $name (code $code) to Drive…"
curl -fsS -X PATCH "https://www.googleapis.com/upload/drive/v3/files/$APK_ID?uploadType=media&fields=id,size" \
  -H "Authorization: Bearer $token" -H "Content-Type: application/vnd.android.package-archive" \
  --data-binary @"$apk"; echo
curl -fsS -X PATCH "https://www.googleapis.com/upload/drive/v3/files/$JSON_ID?uploadType=media&fields=id,size" \
  -H "Authorization: Bearer $token" -H "Content-Type: application/json" \
  --data-binary @"$manifest"; echo
rm -f "$manifest"
