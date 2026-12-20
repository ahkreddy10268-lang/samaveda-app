# Setting up the real SaMaVeDa backend

Today the app only talks to a test server on the Mac (`demo-samaveda`). Real
families need a real Firebase project. Steps marked **You** need the
academy's Google account; steps marked **Claude** are done in this repo after
you send the values.

## 1. Create the project (You)

1. Go to https://console.firebase.google.com and click **Add project**.
   Name it, for example, *SaMaVeDa Music Academy*. Google Analytics is optional.
2. **Upgrade to the Blaze (pay-as-you-go) plan** (bottom-left, *Upgrade*).
   Cloud Functions need it. A billing card is required; a small academy
   normally stays within the free monthly allowance. Set a budget alert
   (for example ₹500) under *Usage and billing*.
3. **Firestore Database** → *Create database* → *Production mode* →
   location **asia-south1 (Mumbai)**. The functions run in the same region.
4. **Authentication** → *Get started* → enable **Phone** (parents and
   students) and **Email/Password** (teachers, branch staff, admins).
5. **Project settings → Your apps → Add app → Android.** Package name: the
   final app ID from the release checklist (not `com.example…`). Skip the
   `google-services.json` download; the app reads the values below instead.
6. Send Claude these four values from *Project settings → Your apps*:
   project ID, API key, App ID, and the *Project number* (sender ID).
   They identify the app, not a password, but keep them out of public posts.

## 2. Connect the app (Claude)

1. Copy `firebase.prod.example.json` to `firebase.prod.json` (never
   committed) and fill in the four values.
2. Production builds use `--dart-define-from-file=firebase.prod.json`
   (`tool/build_release.sh`). They refuse to start if a value is missing or if
   the sample-content flag is on. Test mode, preview sign-in and open login only
   work in debug builds, so a release build can't switch them on.

## 3. Deploy (Claude, only after you say "deploy")

```
npx firebase deploy --project <project-id> --only firestore:rules,firestore:indexes,functions
```

This puts the security rules and all 51 functions on the live server. You
sign in once with `npx firebase login` on this Mac.

## 4. First admin account (Claude + You)

Roles come only from server-set account claims, so the first admin is created
once with a short admin script (your email, a temporary password you change
on first sign-in). After that, admins invite everyone else from the app.

## 5. Gates before real families sign up

These are deliberate safety switches in `functions/index.js`. They stay
closed until the academy decides:

| Gate | Today | To open it |
|---|---|---|
| **Real personal data** (`LIVE_PERSONAL_DATA`) | Off: every record must be marked sample | Academy approves privacy and consent wording |
| **Consent versions** (`APPROVED_CONSENT_VERSIONS`) | Empty: consent capture disabled | Approved consent text, then its version is listed |
| **App Check** | Enforced on the live server | Link the Play Console app under *App Check → Play Integrity* (after the first Play upload) |
| **Phone sign-in** | Needs the app's signing fingerprints | Add the SHA-256 of the upload key and of Play App Signing under *Project settings → Your apps* |

Until the first two are open, the live server accepts only records marked as
samples, which is the right setting for the teacher and family trial.
