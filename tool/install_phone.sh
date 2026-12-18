#!/usr/bin/env bash
# Builds the test-mode debug APK, points the phone at the Mac's Firebase
# emulators over USB, installs with `adb install -r` and checks the launch.
#
# Usage (repo root, emulators running, phone on USB):
#   tool/install_phone.sh            build + reverse ports + install + launch
#   tool/install_phone.sh --reverse  only re-apply the port forwards (after a
#                                    cable replug or adb restart; no rebuild)
# Pick a phone with ANDROID_SERIAL=<serial> when more than one is attached.
# FLAVOR=music builds "Music Learning" (installs beside the academy app);
# the default FLAVOR=academy is the original app.
set -euo pipefail
cd "$(dirname "$0")/.."

ADB="${ADB:-$HOME/Library/Android/sdk/platform-tools/adb}"
FLAVOR="${FLAVOR:-academy}"
PKG=com.example.hemanthreddy
[[ "$FLAVOR" == music ]] && PKG=com.example.hemanthreddy.music
# Auth, Firestore, Functions, Storage (Storage is not configured in
# firebase.json yet; forwarding its default port is harmless).
PORTS=(9099 8080 5001 9199)

"$ADB" wait-for-device
reverse() {
  for p in "${PORTS[@]}"; do "$ADB" reverse "tcp:$p" "tcp:$p" >/dev/null; done
  echo "Forwarded to the Mac: ${PORTS[*]}"
  "$ADB" reverse --list
}

if ! curl -s -o /dev/null --max-time 3 http://127.0.0.1:9099/; then
  echo "WARNING: the Auth emulator is not answering on 127.0.0.1:9099." >&2
  echo "Start it: cd firebase-tests && npx firebase emulators:start --project demo-samaveda --only auth,firestore,functions" >&2
fi

if [[ "${1:-}" == "--reverse" ]]; then reverse; exit 0; fi

# Owner 2026-12-18: Music Learning opens any sign-in (debug only).
OPEN_LOGIN=false
[[ "$FLAVOR" == music ]] && OPEN_LOGIN=true
flutter build apk --debug --flavor "$FLAVOR" \
  --dart-define=BACKEND=emulator \
  --dart-define=EMULATOR_HOST=127.0.0.1 \
  --dart-define=TEST_MODE=true \
  --dart-define=CONTENT_REVIEW=true \
  --dart-define=OPEN_LOGIN=$OPEN_LOGIN
reverse
"$ADB" install -r "build/app/outputs/flutter-apk/app-$FLAVOR-debug.apk"
"$ADB" logcat -c
"$ADB" shell monkey -p "$PKG" -c android.intent.category.LAUNCHER 1 >/dev/null 2>&1
sleep 6
if "$ADB" shell pidof "$PKG" >/dev/null; then echo "Launched: $PKG is running."
else echo "FAIL: $PKG is not running after launch." >&2; exit 1; fi
if "$ADB" logcat -d | grep -E "FATAL EXCEPTION|E/flutter" | head -5 | grep -q .; then
  echo "FAIL: errors in logcat (above)." >&2; exit 1
fi
echo "No crash or Flutter errors in logcat."
