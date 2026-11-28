#!/usr/bin/env bash
# Proves preview mode is debug-only by inspecting real build output.
#   positive control: debug APK built with PREVIEW_AUTH=true contains preview strings
#   negative checks:  release APKs (with and without PREVIEW_AUTH=true) contain none
# Usage: tool/verify_preview_isolation.sh   (run from the repo root; ~3 builds)
set -euo pipefail
cd "$(dirname "$0")/.."

MARKERS=("preview-read-only" "preview-guardian" "Preview as" "Local preview with synthetic data")
APK=build/app/outputs/flutter-apk
fail=0

has_marker() { # $1 = member path inside the apk, $2 = apk
  local blob; blob=$(unzip -p "$2" "$1" | strings)
  for m in "${MARKERS[@]}"; do grep -qF "$m" <<<"$blob" && { echo "$m"; return 0; }; done
  return 1
}

echo "== positive control: debug + PREVIEW_AUTH=true =="
flutter build apk --debug --dart-define=PREVIEW_AUTH=true >/dev/null
if m=$(has_marker assets/flutter_assets/kernel_blob.bin $APK/app-debug.apk); then
  echo "PASS: control contains '$m' (the check can see preview code)"
else echo "FAIL: control has no preview strings; the check is blind"; fail=1; fi

for define in "" "--dart-define=PREVIEW_AUTH=true"; do
  echo "== release ${define:-(no define)} =="
  flutter build apk --release --target-platform android-arm64 $define >/dev/null
  if m=$(has_marker lib/arm64-v8a/libapp.so $APK/app-release.apk); then
    echo "FAIL: release contains preview string '$m'"; fail=1
  else echo "PASS: no preview strings in release libapp.so"; fi
done
exit $fail
