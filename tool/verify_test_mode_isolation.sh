#!/usr/bin/env bash
# Proves test mode (the "Sign in as…" screen, seeded accounts, emulator codes)
# is debug-only by inspecting real build output.
#   positive control: debug APK built with TEST_MODE=true contains the markers
#   negative checks:  release APKs (with and without TEST_MODE=true) contain none
# Usage: tool/verify_test_mode_isolation.sh   (run from the repo root; 3 builds)
set -euo pipefail
cd "$(dirname "$0")/.."

MARKERS=("Test-Only-2026!" "gachibowli.staff@samaveda.test" "verificationCodes" "Test mode · error code" "Parent with 2 children")
APK=build/app/outputs/flutter-apk
fail=0

has_marker() { # $1 = member path inside the apk, $2 = apk
  local blob; blob=$(unzip -p "$2" "$1" | strings)
  for m in "${MARKERS[@]}"; do grep -qF "$m" <<<"$blob" && { echo "$m"; return 0; }; done
  return 1
}

echo "== positive control: debug + TEST_MODE=true =="
flutter build apk --debug --dart-define=TEST_MODE=true >/dev/null
if m=$(has_marker assets/flutter_assets/kernel_blob.bin $APK/app-debug.apk); then
  echo "PASS: control contains '$m' (the check can see test-mode code)"
else echo "FAIL: control has no test-mode strings; the check is blind"; fail=1; fi

for define in "" "--dart-define=TEST_MODE=true" "--dart-define=TEST_MODE=true --dart-define=BACKEND=emulator"; do
  echo "== release ${define:-(no define)} =="
  # shellcheck disable=SC2086
  flutter build apk --release --target-platform android-arm64 $define >/dev/null
  if m=$(has_marker lib/arm64-v8a/libapp.so $APK/app-release.apk); then
    echo "FAIL: release contains test-mode string '$m'"; fail=1
  else echo "PASS: no test-mode strings in release libapp.so"; fi
done
exit $fail
