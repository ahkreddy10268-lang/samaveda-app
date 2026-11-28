# Academy decision register — evidence audit

- **Audited document:** `docs/academy-decisions.md` (uncommitted)
- **Status:** supporting technical evidence only. The authoritative academy
  decision register is `docs/academy-decisions.md`; this audit is not a
  second decision record and decides nothing.
- **Branch:** `feature/guest-home-integration`
- **Date:** 2026-11-27
- **Method:** read-only inspection of executable code and configuration
  (`lib/`, `functions/`, `firestore.rules`, `firebase.json`, `firebase-tests/`,
  `android/`, `ios/`, `macos/`, `pubspec.yaml`). Nothing was run against a real
  Firebase project; no tests were re-run for this audit. Generated folders
  (`build/`, `node_modules/`, `ephemeral/`) and lock files were excluded except
  where noted.

Status key: **Verified** (code or config proves it) · **Partially verified**
(proved in part; the rest depends on SDK or platform behaviour not exercised
here) · **Not implemented** (no code exists) · **Unable to verify** (cannot be
established from the repository).

---

## 1. App Check

### 1.1 Flutter client initialization

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| App Check is **not initialized** anywhere in the client. | Verified | `lib/core/backend/backend.dart` `Backend.init()`; whole-repo search for `AppCheck` / `app_check` | `Backend.init()` initializes Firebase, Auth, Firestore and Functions emulators only. It ends with a `ponytail:` comment saying App Check will be activated with the real project. No `FirebaseAppCheck.instance.activate` call exists in `lib/` or `test/`. | — |
| The `firebase_app_check` package is a declared dependency and its native plugin is registered on iOS and macOS. | Verified | `pubspec.yaml` (`firebase_app_check: ^0.5.2`); `ios/Runner/GeneratedPluginRegistrant.m`; `macos/Flutter/GeneratedPluginRegistrant.swift` | Plugin registration is generated boilerplate. It makes the plugin available but does not activate App Check. | — |
| No difference by build mode, flavor or platform, because nothing is initialized. | Verified | `backend.dart` (`BackendMode`, `String.fromEnvironment('BACKEND')`); `android/app/src/` has only `debug`, `main`, `profile` (no flavors) | The only build switch is `BACKEND=emulator` (vs. default `off`). It has no App Check branch. | — |
| No debug provider, debug token or emulator App Check token is configured. | Verified | Whole-repo search; `backend.dart` | No provider or token appears in code or config. | — |
| No real Firebase platform configuration exists. | Verified | No `google-services.json`, `GoogleService-Info.plist` or `lib/firebase_options.dart`; `backend.dart` uses placeholder `FirebaseOptions` for `demo-samaveda` | A client cannot currently reach a real project at all. | — |
| A default (release) build never initializes Firebase. | Verified | `backend.dart` `Backend.init()` returns early when `!enabled`; `lib/main.dart` | With no `BACKEND` define the mode is `off`, so the shipped Guest-only build makes no Firebase requests. | — |

### 1.2 Backend enforcement

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| All 11 callable functions are declared with `enforceAppCheck: !EMULATOR`. | Verified | `functions/index.js` `opts` (line 29), used by `inviteStaff`, `setAccountDisabled`, `createGuardian`, `createStudent`, `linkGuardian`, `unlinkGuardian`, `claimGuardianAccess`, `recordGuardianConsent`, `createAdmission`, `updateAdmissionStatus`, `submitDemoRequest` | `EMULATOR` is `process.env.FUNCTIONS_EMULATOR === 'true'`. Enforcement is configured **on** whenever that variable is not `'true'`, i.e. in a deployed function. | Not exercised on a deployed function. |
| No explicit App Check token validation or other mechanism exists. | Verified | `functions/index.js`; `functions/reference.js`; `functions/invite.js` | Enforcement relies solely on the `firebase-functions` v2 `onCall` option (`firebase-functions ^6.0.0`). There are no HTTP (`onRequest`) or trigger functions. | — |
| Firestore and Auth App Check enforcement are not configured in the repository. | Unable to verify | `firebase.json`; `firestore.rules` | Firestore/Auth App Check enforcement is a console/project setting, not repository config. No project exists yet. | Whether it will be enabled. |

### 1.3 Emulator behaviour

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| In the Functions emulator, App Check enforcement is switched off by the code. | Verified | `functions/index.js` `EMULATOR`, `opts`; `firebase-tests/package.json` (`firebase emulators:exec --project demo-samaveda`) | The emulator sets `FUNCTIONS_EMULATOR=true`, so `enforceAppCheck` is `false`. | — |
| Emulator tests do not send App Check tokens and do not use a debug provider. | Verified | `firebase-tests/tests/*.test.js` (no App Check references); `functions.test.js` "admin actions need a sign-in from the last hour" sends an unsigned bearer token directly | Tests pass because enforcement is off in the emulator, not because App Check is satisfied. | — |

### 1.4 Expected production behaviour

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| Today, an ordinary production (default release) app makes **no** backend request at all. | Verified | `backend.dart` (`BackendMode.off` default) | No function or Firestore call is made, so App Check is not reached. | — |
| If a client were connected to a real project without further work, its callable requests would be expected to be rejected. | Partially verified | `functions/index.js` `opts`; `backend.dart` (no activation) | Deployed functions are configured to enforce App Check, and the client would send no App Check token. The rejection itself is documented `firebase-functions` behaviour, not observed here. | Exact error seen by the app; behaviour on each platform. |

---

## 2. Student role provisioning

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| No server path grants the `student` role. | Verified / Not implemented | `functions/index.js`: the only `setCustomUserClaims` calls are in `inviteStaff` (roles limited to `STAFF_ROLES` = admin, staff, teacher) and `claimGuardianAccess` (role `guardian`) | No callable, trigger or other server process sets `role: 'student'` or a `studentId` claim. | — |
| Student records are separate from sign-in identities. | Verified | `functions/index.js` `createStudent` (writes `authUid: null`); `firebase-tests/seed.mjs` `student()` (`authUid: null`) | A student **profile record** in `students/` is created by staff/admin; it is never linked to an authentication account. | — |
| A guardian or staff account cannot be promoted to student. | Verified | `inviteStaff` (role must be in `STAFF_ROLES`; refuses an email that already has another role); `claimGuardianAccess` (refuses a token with another role) | Neither path can produce a student role, and each refuses to change an existing different role. | — |
| No client path can write or change a role. | Verified | `firestore.rules` (all `allow write: if false`, including `users/{uid}` and the `/{document=**}` catch-all); `lib/` has no direct Firestore writes (all changes go through callables in `academy_repository.dart`, `identity_service.dart`, `functions_demo_request_repository.dart`) | Roles come only from server-set custom claims. | — |
| Students cannot currently sign in independently. | Verified | Above; `lib/features/identity/presentation/session_gate.dart` | Even if a student claim existed, the app shows only a "Your student space is being prepared" placeholder. | — |
| Rules and client already recognise a student role. | Verified | `firestore.rules` `isStudent()` on `students/{studentId}`; `lib/features/identity/domain/session.dart` `AppRole.student`; `rules.test.js` student cases | Read access for a future student account is modelled and tested; provisioning is not. | — |
| Whether the absence is deliberate. | Unable to verify (from code) | `docs/design-inventory.md` "Blocking decisions" #4; `docs/qa/backend-foundation-qa.md` "Still needs an academy decision" | Project documents record it as waiting on the academy's age decision. No code comment states the intent. | Developer intent beyond those documents. |

---

## 3. Teacher assignment and class data

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| Student records have a `teacherUids` field, always created empty. | Verified | `functions/index.js` `createStudent`; `seed.mjs` `student()` | The data structure exists. | — |
| No workflow assigns teachers to students. | Not implemented | `functions/index.js` (no function writes `teacherUids`); `lib/features/admin/data/academy_repository.dart` (no such call) | Because rules let a teacher read a student only if listed in `teacherUids`, teachers can read no student records in practice. | — |
| Teachers receive branches but not courses. | Verified | `inviteStaff` (`branches` claim, required for non-admins); no course field for staff | Branch scope exists for teachers; course assignment for teachers does not. | — |
| Students are assigned courses and a branch. | Verified | `createStudent` (`branchId`, `courseIds` from technical lists `COURSES`, `BRANCHES`) | These lists are technical constants, not academy-approved per-branch offerings. | — |
| No class, batch, schedule or attendance records exist. | Not implemented | `firestore.rules` (no such collections; catch-all denies); `functions/index.js`; `lib/` | The only "schedule" items are guest marketing/locked-feature screens and the admission status `demo_scheduled`, which stores no date or time. | — |
| The teacher home is a placeholder. | Verified | `session_gate.dart` ("Your Teacher workspace is being prepared") | — | — |
| Seed and test data contain no assignments that could pass as academy data. | Verified | `seed.mjs` (one "Test Teacher" on a `.test` address, `teacherUids: []`, records flagged `synthetic: true`, surnames "Testchild"/"Sample"); `rules.test.js` (`teacherUids: ['t1']` on test-only fixture `s1`) | The only populated assignment is an in-memory rules-test fixture with a placeholder id. | — |

---

## 4. Other register claims

| Finding | Status | Source | Evidence establishes | Unknown |
|---|---|---|---|---|
| Synthetic-only enforcement on the server. | Verified | `functions/index.js` `requireSynthetic`, `LIVE_PERSONAL_DATA`; called by `createGuardian`, `createStudent` **and `submitDemoRequest`**; test `functions.test.js` (`live-data-disabled`) | Records not flagged `synthetic: true` are refused unless the environment variable `LIVE_PERSONAL_DATA` is `'true'`. No `.env` file in `functions/` sets it. | The value in a future deployed environment. `createAdmission`, `linkGuardian` and `updateAdmissionStatus` do not call `requireSynthetic` (they reference existing records). |
| Consent recording is refused. | Verified | `functions/index.js` `APPROVED_CONSENT_VERSIONS = []`, `recordGuardianConsent`; `linkGuardian` writes `consent: null`; test `functions.test.js` (`consent-not-configured`) | Any version is refused before any write. | — |
| Staff invitation saved but not sent. | Verified | `functions/invite.js` `isLocalTest`, `inviteDelivery`; `functions/index.js` `inviteStaff` (`pending_delivery` / `local_test_link`); `lib/features/admin/presentation/admin_staff.dart` `showTestLink` (`!kReleaseMode && BackendMode.emulator`); `invite.test.js` | A link is generated only when `FUNCTIONS_EMULATOR=true` **and** the project id starts with `demo-`. Otherwise the invitation is stored as `pending_delivery` and no link exists. Note: the account and role claim are still created at invitation time. | On-device release behaviour (widget-tested only, per QA closure). |
| Admin recent sign-in requirement. | Verified, narrower than worded | `functions/index.js` `requireCaller` (`fresh`, `ADMIN_FRESH_SECONDS = 3600`); test "admin actions need a sign-in from the last hour" | Applies only when the caller's role is `admin`, on functions called with `fresh: true` (all staff/admin functions). Staff-role callers of the same functions are not subject to it. | — |
| Firebase project and deployment dependencies. | Verified | No `.firebaserc`, `google-services.json`, `GoogleService-Info.plist` or `firebase_options.dart`; `firebase.json` defines rules, indexes, functions and emulators only; `functions/index.js` `setGlobalOptions({ region: 'asia-south1', maxInstances: 10 })` | Nothing is linked to a real project. | Blaze requirement is platform policy, not provable from the repository. |
| Emulator-only client wiring. | Verified | `backend.dart` (placeholder options, `demo-samaveda`, emulator hosts); `android/app/src/debug/AndroidManifest.xml` (network security config in debug only) | Matches the QA closure statement that the release build has no cleartext override. | — |

---

## Corrections made to `docs/academy-decisions.md`

1. **§1, decision 1.5** — replaced "Functions already require App Check …
   every function call from a real app would be refused" with a statement of
   what the code configures (`enforceAppCheck: !EMULATOR` on all callables),
   that the client does not activate App Check, and that the resulting
   rejection is expected but not yet observed.
2. **§1, "What happens now"** — noted that the default build never
   initializes Firebase, and that no debug provider or token is configured.
3. **§2, "What happens now"** — added `submitDemoRequest` to the functions
   that enforce synthetic-only records.
4. **§3, "What happens now"** — narrowed the recent-sign-in statement to
   admin-role callers; noted the account and role are created at invitation.
5. **§4, "What happens now"** — stated that student profile records
   (`authUid: null`) are separate from sign-in accounts.
6. **§5, "What happens now"** — noted teachers receive branches but no courses.

No academy policy, legal wording, age threshold or teaching data was added.
