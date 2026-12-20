#!/usr/bin/env bash
# Builds the signed Play Store bundle against the real Firebase project.
# Needs android/key.properties and firebase.prod.json (both untracked);
# see docs/release-checklist.md. Usage: FLAVOR=music tool/build_release.sh
set -euo pipefail
cd "$(dirname "$0")/.."
FLAVOR="${FLAVOR:?Set FLAVOR=music or FLAVOR=academy}"
[[ -f android/key.properties ]] || { echo "Missing android/key.properties (signing key)." >&2; exit 1; }
[[ -f firebase.prod.json ]] || { echo "Missing firebase.prod.json (copy firebase.prod.example.json)." >&2; exit 1; }
flutter build appbundle --release --flavor "$FLAVOR" --dart-define-from-file=firebase.prod.json
echo "Bundle: build/app/outputs/bundle/${FLAVOR}Release/app-${FLAVOR}-release.aab"
