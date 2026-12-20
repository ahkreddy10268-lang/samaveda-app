# Release checklist: Play Store internal testing

What exists in the repo: release signing that reads `android/key.properties`
(debug key when that file is missing), `tool/build_release.sh`, and the
production backend switch (`docs/production-backend-setup.md`).

## Decisions for the owner

- [ ] **Which app ships**: *Music Learning* (the Stitch app, flavor `music`)
      or the original *SaMaVeDa Music Academy* (flavor `academy`).
- [ ] **Final app ID.** Play Store rejects IDs starting with `com.example`.
      Pick one you will keep for good, for example
      `in.saamavedamusicacademy.app`. It cannot change after the first upload.
- [ ] **Store name and icon.** The current icons are placeholders made for
      the phone build.
- [ ] **Google Play developer account** (one-time US$25, in the academy's name).

## Signing key (You, once)

Create the key on this Mac and keep two backups (it can never be recreated):

```
keytool -genkey -v -keystore ~/samaveda-upload.jks -keyalg RSA -keysize 2048 \
  -validity 10000 -alias upload
```

Then create `android/key.properties` (already ignored by git):

```
storePassword=<the password you chose>
keyPassword=<the password you chose>
keyAlias=upload
storeFile=/Users/<you>/samaveda-upload.jks
```

Claude never reads or prints these passwords.

## Build and upload

1. Real backend set up and `firebase.prod.json` in place.
2. `FLAVOR=music tool/build_release.sh` → `build/app/outputs/bundle/musicRelease/app-music-release.aab`.
3. Play Console → *Create app* → *Testing → Internal testing* → upload the
   `.aab` → add the teacher and trial families as testers by email.
4. Copy the *App signing key* SHA-256 from Play Console into Firebase (phone
   sign-in and App Check need it).

## Before the first real family

- [ ] Real academy payment details (UPI ID, bank account, QR) replace the
      "awaiting details" placeholders.
- [ ] Teacher reviews the raga descriptions.
- [ ] Privacy and consent wording approved (opens the real-data gate).
- [ ] Release APK size: about 107 MB today, mostly bundled photos. Compress
      the photos before the public release.
