# Backend Foundation — QA closure

- **Branch:** `feature/guest-home-integration` (not merged to `main`)
- **Base:** `f683012`. This batch is the commit that adds this file
  (`git log -1 -- docs/qa/backend-foundation-qa.md`).
- **Environment:** local Firebase Emulator Suite only (project `demo-samaveda`),
  Pixel 8 Android emulator, app built with `--dart-define=BACKEND=emulator`.
- **Data:** synthetic seed only (`firebase-tests/seed.mjs`). No real Firebase
  project, billing, deployment, production resource or real person's data was used.

## Device journeys (Pixel 8)

Screenshots: `docs/qa/backend-foundation-screens/`.

| Journey | Result | Evidence |
|---|---|---|
| Baseline before fixes: disable a signed-in staff account, relaunch | **Failed**: admin screens and records still shown (cached token valid up to 1 h) | `00_baseline_disabled_still_had_access.png` |
| Disabled account (after fixes): staff with a student record open; owner disables via `setAccountDisabled`; app resumed | Pass: "Account disabled", open record closed, Back leaves app, new sign-in refused ("This account has been disabled") | `01`, `03`, `04` |
| Expired session: owner with a record open; account invalidated on the server; app resumed | Pass: "Session expired", record closed, "Sign in again" opens sign-in, Back → guest Home | `05`, `06` |
| Sign-out with stale state: owner signs out | Pass: guest app; Back leaves the app; relaunch stays signed out | `07`, `08`, `09` |
| No family link: invited guardian with no children (`+919800000103`) | Pass: My Family with "No children linked yet", no records | `10` |
| No family link: uninvited number (`+919811111111`) | Pass: "This account isn't linked yet" | `11` |
| Guest demo booking reference | Pass: confirmation shows `SMV-6EZWUW`; Firestore id `OUObIfw4…` not shown | `12` |
| Admin views show the same reference | Pass: enquiry tile and the admission created from it | `13`, `14` |
| Staff invitation, local test build | Pass: test link shown; invitation stored as `local_test_link`, no `oobCode` in invitations, audit logs or emulator log | `15` |

## Fixes made in this batch

| Area | Files | Why |
|---|---|---|
| Disabled accounts lose data access immediately | `firestore.rules`, `functions/index.js` (`setAccountDisabled`), `firebase-tests/seed.mjs` | Rules now refuse any request from an account with a `disabledAccounts/{uid}` marker, which the function writes on disable and removes on enable. |
| Sessions re-confirmed with the server | `identity/data/identity_service.dart` | Forced token refresh once per account per launch and on every resume (`recheck`). Disabled → "Account disabled"; rejected token → "Session expired". Offline keeps the cached session. |
| No stale pages after losing a session | `identity/presentation/session_gate.dart` | Sign-out, disable, expiry or account change closes every page opened under the old session. "Sign in again" opens sign-in. |
| Admin page pushes threw a Hero assertion | `admin_people.dart`, `admin_staff.dart` | Floating buttons in the kept-alive tabs shared the default Hero tag. Found by the new gate tests. |
| Friendly booking reference | `functions/reference.js`, `functions/index.js`, `academy_records.dart`, `admin_admissions.dart`, `seed.mjs` | Server makes `SMV-` plus 6 random characters (no 0/O/1/I) and reserves it in `demoReferences/{ref}` in the same transaction as the request; collision draws again (5 tries). Only the reference is returned. Admissions copy it. Not personal data and not a credential; client reads of `demoReferences` are denied. |
| Invitation link isolation | `functions/invite.js`, `functions/index.js`, `admin_staff.dart` | Link generated and returned only when running in the Functions emulator under a `demo-*` project; otherwise not generated, invitation status `pending_delivery`. App shows the link only in non-release emulator builds; otherwise "Invitation saved, not sent". The link is never stored, logged or audited. |

Tests added: `firebase-tests/tests/reference.test.js`, `invite.test.js`, plus
cases in `functions.test.js`, `rules.test.js` and
`test/features/identity/identity_admin_test.dart`.

## Automated results (final run)

| Suite | Result |
|---|---|
| Backend (rules + functions + reference + invite), `emulators:exec` | **74/74 pass** |
| `flutter analyze` | No issues |
| `flutter test` | **187/187 pass** |
| `flutter build apk --debug --dart-define=BACKEND=emulator` | Builds |
| `flutter build apk --release` (default, Guest-only) | Builds; merged manifest has no cleartext/network-security override; no `10.0.2.2` in the APK |

Protections re-checked by tests: all client writes denied; server role and
branch checks; role escalation blocked; synthetic-only rule; consent capture
refused; admission transition order; admin sign-in within the last hour
(new test with an old `auth_time`); disabled accounts refused by functions
and, now, by rules.

## Verified only by automated tests

- Production invitation state ("Invitation saved, not sent"; link never shown):
  widget tests plus `invite.test.js` for production configurations. A release
  build cannot reach the local emulator (cleartext is debug-only), so this was
  not shown on the device.
- Sign-out closing open pages, and the resume re-check: widget tests (device
  sign-out happens from the More tab, which has no open pages above it).
- Reference collisions, exhaustion and concurrency: `reference.test.js`.
- Disabled accounts denied by rules with a still-valid token: rules and
  functions tests.

## Known limitations

- **Revocation in the Auth emulator:** `revokeRefreshTokens` is not enforced
  on token refresh (verified over REST: refresh accepted; production Firebase
  returns `TOKEN_EXPIRED`). The device "expired" journey therefore used a
  server-side account removal (`USER_NOT_FOUND`), which goes through the same
  app path. Revocation itself still needs checking on a real project.
- **Listeners already open:** Firestore checks rules when a listener starts
  and when documents change, so a listener opened before a disable keeps
  showing its last results until the app re-checks (on resume or next
  launch). New queries are refused at once.
- Re-checks run at launch and on resume, not on a timer while the app stays
  in the foreground.

## Still needs an academy decision

Real Firebase project and billing (Blaze), App Check providers, privacy and
consent wording, data retention, invitation email delivery, admin MFA, the age
for independent student sign-in, and teacher-to-student and class data. See
`docs/design-inventory.md`.
