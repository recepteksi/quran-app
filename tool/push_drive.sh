#!/usr/bin/env bash
# Overwrites the Quran APK and quran-update.json on the owner's Drive in place
# (ids and links stay). The service account signs in with its JSON key
# (DRIVE_SA_KEY, default ~/.config/prayer-times-tv/drive-sa.json; never commit or
# print it). File ids: APK_ID / JSON_ID from the environment (the release
# workflow's variables) or tool/drive_ids.env on the Mac:
#   APK_ID=…   JSON_ID=…
# The owner uploads both files once by hand (the service account cannot create
# files); every later release only overwrites them. Runs on macOS and on Linux.
#   tool/push_drive.sh [path/to/app-release.apk]
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ -z ${APK_ID:-} || -z ${JSON_ID:-} ]]; then source tool/drive_ids.env; fi
SA_KEY=${DRIVE_SA_KEY:-$HOME/.config/prayer-times-tv/drive-sa.json}

b64url() { openssl base64 -A | tr '+/' '-_' | tr -d '='; }

sa_token() {
  [[ -f $SA_KEY ]] || { echo "Service-account key not found: $SA_KEY" >&2; return 1; }
  local email pem now header claims unsigned sig
  email=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["client_email"])' "$SA_KEY")
  pem=$(mktemp); chmod 600 "$pem"
  python3 -c 'import json,sys;sys.stdout.write(json.load(open(sys.argv[1]))["private_key"])' "$SA_KEY" > "$pem"
  now=$(date +%s)
  header=$(printf '{"alg":"RS256","typ":"JWT"}' | b64url)
  claims=$(printf '{"iss":"%s","scope":"https://www.googleapis.com/auth/drive","aud":"https://oauth2.googleapis.com/token","iat":%d,"exp":%d}' \
    "$email" "$now" $((now + 3600)) | b64url)
  unsigned="$header.$claims"
  sig=$(printf '%s' "$unsigned" | openssl dgst -sha256 -sign "$pem" | b64url)
  rm -f "$pem"
  curl -fsS https://oauth2.googleapis.com/token \
    --data-urlencode 'grant_type=urn:ietf:params:oauth:grant-type:jwt-bearer' \
    --data-urlencode "assertion=$unsigned.$sig" |
    python3 -c 'import json,sys;print(json.load(sys.stdin)["access_token"])'
}
token=$(sa_token)

apk=${1:-build/app/outputs/flutter-apk/app-release.apk}
[[ -f $apk ]] || { echo "APK not found: $apk" >&2; exit 1; }
manifest=$(mktemp)
tool/write_manifest.sh "$apk" "$APK_ID" > "$manifest"
name=$(python3 -c 'import json,sys;d=json.load(open(sys.argv[1]));print(d["versionName"],"code",d["versionCode"])' "$manifest")

echo "Publishing Quran $name to Drive…"
curl -fsS -X PATCH "https://www.googleapis.com/upload/drive/v3/files/$APK_ID?uploadType=media&fields=id,size" \
  -H "Authorization: Bearer $token" -H "Content-Type: application/vnd.android.package-archive" \
  --data-binary @"$apk"; echo
curl -fsS -X PATCH "https://www.googleapis.com/upload/drive/v3/files/$JSON_ID?uploadType=media&fields=id,size" \
  -H "Authorization: Bearer $token" -H "Content-Type: application/json" \
  --data-binary @"$manifest"; echo
rm -f "$manifest"
