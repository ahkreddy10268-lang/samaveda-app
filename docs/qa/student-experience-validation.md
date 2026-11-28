# Student experience validation

Date: 2026-11-27. Results are kept separate by source. Nothing on the phone is counted as verified until the owner has done it by hand.

## Automated

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 254 passed, 0 failed. New: `test/features/student/student_experience_test.dart`, `test/features/identity/entry_flow_test.dart`. Updated: onboarding (Skip and Explore now land on Welcome), preview sign-in (role chooser), Student Home (new tabs), session gate (Student Home text). |
| Backend (`firebase-tests`, `npm test`) | 74 passed, 0 failed. Backend unchanged in this batch. |
| Android debug build | Built (preview review build: `PREVIEW_AUTH=true`, `REPLAY_ONBOARDING_EVERY_LAUNCH=true`) |
| Android release build | Built, 71.9 MB. Strings check on `libapp.so`: "Preview Mode", "Preview as a student", `PREVIEW_AUTH`, `REPLAY_ONBOARDING` and `10.0.2.2` all absent. Welcome and Student access are present. |

What the automated tests cover:

- **Invented values:** every Student tab and Me page is checked for `%`, `₹`, named gurus, the sample student, "Grade", "Streak" and clock times. None appear.
- **Routing:** all four member roles route from Welcome to their correct Home, and sign-out lands on Guest Home.
- **Returning user:** a signed-in user skips Welcome.
- **No sign-up:** neither the Student entry nor the activation guides contain a form, and the no-backend build shows no sign-in form.
- **Practice log:** sessions under a minute are not saved; sessions are kept per account and survive a reload.
- **Schedule:** shows the real week.
- **Large text:** no overflow at 320 dp and 2× text on Home, Practice, Growth, Learning and Schedule.

## Emulator (Android 16, `emulator-5554`)

Preview build. Screenshots are in `docs/qa/student-experience-screens/emulator_*.png`:

- Onboarding skip, then Welcome.
- Sign in roles.
- Student access, then Preview as a student, then Student Home.
- Learning, Practice, Growth, then Shruti.
- Me.
- Activate roles, then Accept your invitation.

## Physical phone (Redmi Note 12 Pro+ 5G, 22101316UP, Android 14)

| Item | Result |
|---|---|
| `adb devices -l`, `flutter devices` | Phone listed (Android 14, API 34) |
| Install | `adb install -r`, update only. First install time unchanged (13:49:13), last update 23:08:51. App data kept. |
| Build on phone | Debug preview review build, SHA-1 `914c02d3089a…`. Preview mode and the onboarding replay are on, so Welcome appears at every launch. |
| Launch | Started with `am start`. The screen was asleep, so no screenshot. **Not visually verified.** |
| Interactions | **None verified yet.** MIUI blocks injected taps; the checklist below is for the owner. |

### Manual checklist for the phone (record ✅ or ❌ and a note)

1. Open the app. Onboarding, then Skip. Welcome shows "Already with SaMaVeDa?" and "New to SaMaVeDa?".
2. Sign in. Five rows: Student, Parent or guardian, Teacher or guru, Admin or owner, Guest. Back returns to Welcome.
3. Student shows "Student accounts aren't open yet". Tap **Preview as a student**: Student Home with the preview badge.
4. Home: "From the academy" is first. Tap News and recitals, then Back. Tap the bell: Notifications is empty.
5. Start practice opens the Practice tab. Start, wait over a minute, then **Finish and save**: "Saved: 1 min". Today and Recent sessions update.
6. Learning: tap Vocal for the course page, then Back.
7. Growth: tap Shruti for its meaning and "No observations yet", then Back.
8. Home shortcuts: Schedule shows this week's dates and you can tap another day. Then Attendance, Certificates, Help.
9. Me: open all six rows, then Back from each.
10. Sign out, then confirm. You land on Guest Home.
11. Relaunch. Sign in, then Teacher or guru: any text signs in to preview Teacher Home. Repeat for Parent and Admin.
12. Activate my account: Parent guide, then Continue with mobile number. Teacher guide, then Go to teacher sign-in.
13. Phone Settings: Font size at maximum. Repeat steps 3–8 and check nothing is cut off.
14. Airplane mode on Student Home: tabs still work (no network needed). Turn it off.
15. Android Back from Practice goes to Home, then leaves the app.

## Phone review of the installed preview build (owner, by hand) — technical review only

This is a technical review of the preview build installed at 23:08:51 (SHA-1 `914c02d3089a…`). It is **not** acceptance of the Student design: the owner has directed that Student be rebuilt to follow "AcademyOS — Student Experience v1.0 • Product Blueprint" faithfully. Screenshots from the phone are kept as local QA evidence. Logs: the session scratchpad `manual/student_review.log`.

| Step | Result | Note |
|---|---|---|
| — | Superseded | The review above was paused when the owner redirected Student to the Figma blueprint (2026-11-27). |

## Blueprint Student build (2026-11-28)

### Automated

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | 248 passed (`test/features/student/blueprint_modules_test.dart`: every module root opens in preview and real mode; real mode shows no sample value; the full preview fee payment flow) |
| Backend `npm test` | 74 / 74 |
| Release build | 74.0 MB. "Preview Mode", "Preview state", "Preview: shared states", `PREVIEW_AUTH`, `REPLAY_ONBOARDING` and `10.0.2.2` are absent from `libapp.so`. **Note:** one sample string fragment ("Ananya") is still present in the binary. The sample data is gated at runtime (real accounts never display it; tested), not removed at compile time. |
| Bug found and fixed | Pages pushed from Home sat outside `StudentScope` and crashed when reading Student data. The shell now registers the active scope. Found by the new module test. |

### Emulator

Batch 1 tabs captured (Home, Progress, Schedule, Messages, Profile) in the session scratchpad.

### Physical phone

| Item | Result |
|---|---|
| Install | Debug preview build (`PREVIEW_AUTH=true`, `PREVIEW_ROLE=student`), SHA-1 `73face27728a…`, installed with `adb install -r` at 11:52:17. First install time unchanged, so data is kept. |
| Launch | Opens on the blueprint Dashboard / Home (`docs/qa/student-experience-screens/phone_blueprint_complete_launch.png`). |
| Interactions | **Not verified yet**: the owner must perform them (MIUI blocks injected taps). |

### Owner checklist (mark ✅ / ❌ / not tested, with a note)

The app opens straight into the Student preview.

1. **Home:** profile card, four stats, Current Enrollment, Quick Services, six menu rows, Log Out. Scroll to the bottom; the "Preview: shared states" link opens Network Error, Session Expired, List Loading and Dashboard Loading.
2. **Bottom nav:** Progress, Schedule, Messages, Profile, then Home. Android Back from any tab returns to Home, then exits.
3. **Progress (Attendance):**
   - Tap a dot day for the Session Summary sheet, then View Full Details.
   - Tap the month title for Select Month; choose June for its summary dialog.
   - Use the ⋮ menu for Attendance Log (chips, sort, filter sheet, Load More), Analytics (tap a course for Course Detail), Request Leave (date, reason sheet, attach, Submit, then Request Submitted, then View Request History), Leave History (tap Pending for the Cancel dialog) and Attendance Policy.
4. **Schedule:** Month/Week toggle and the week arrows.
5. **Messages:** search, chips, ✓✓ (Mark All as Read dialog). Open Fee Reminder: Pay Now and View Fee Details.
6. **Profile:**
   - Change Photo sheet.
   - Edit Profile, change a field, then Back: the Save Changes dialog appears. Save shows Profile Updated.
7. **Membership** (Home menu):
   - Preview state chips: Active, Expiring, Expired, None.
   - Renew Now opens Renewal. Switch Auto-Renewal off for the Cancel dialog.
   - Proceed to Payment, then the Select Duration sheet, then Payment: choose the method sheet and the coupon sheet, then Pay. In the Confirm Renewal dialog, Processing leads to Success.
   - Repeat the payment with **Net Banking** to see Payment Failed.
   - From the ⋮ menu: Compare Plans, then Select Plan, then Upgrade, then Confirm Upgrade. Also Membership History: Payment Received opens the Invoice, then the Receipt and Share sheets.
8. **Fee Status** (Quick Services):
   - The five state chips.
   - Pay Now, then Review, Change method, Confirm, Processing, Success. Net Banking leads to Failed.
   - Also check: View All history (filter sheet, sort, Load More), a Paid row for Transaction Detail, View Full Schedule, and the Download sheet.
9. **Certificates** (Quick Services):
   - The Course, Workshop and Achievements chips; search and filter.
   - On the card: Download sheet, then Download Complete. Share sheet, then Shared Successfully.
   - ⋮ actions: Preview, Verification (the Verified, Failed and Expired chips).
10. **Achievements** (menu):
    - Badges, then Detail, then Badge Preview. View All opens Milestone Detail.
    - Timeline chips; tap the 7-Day streak for Celebration.
    - The Share dialog leads to Achievement Shared.
    - ⋮ actions sheet: Filter sheet.
11. **Downloads** (menu):
    - Search with no match for No Results, then Clear Search.
    - Chips, filter sheet, sort sheet.
    - On a file: ⋮ Resource Actions (Open opens the viewer with Prev/Next; Share sheet; Download Again opens Confirm, then Progress, where Cancel shows the dialog, then Failed, then Retry; Remove opens the Delete dialog).
    - An MP3 opens Audio Preview.
    - ⋮ menu: Queue, Offline Library (storage menu: Warning dialog, Storage Full), Progress.
12. **Settings** (menu):
    - Every row.
    - Sheets: Language, Appearance, Time Zone.
    - Notification Preferences: toggle, then Back for Discard Changes; Save for Settings Saved; Reset for Reset Preferences.
    - Storage: Clear Cache dialog.
    - About: Licenses.
    - Connected Devices: device sheet (Session Details, Rename, Remove dialog, Device Removed) and Sign Out All (dialog, then Success).
    - Delete Account: dialog, then Account Deleted (preview: nothing is deleted).
    - Log Out (real): Log Out dialog, then Guest app.
13. **Security** (Settings › Security):
    - Overview and Dashboard chips.
    - Change Password (rules, Weak/Strong, mismatch error, then Update dialog, then Password Updated) and Forgot Password (then Check Your Email).
    - 2FA: method sheet, Verify (a wrong code shows Failed; **528194** passes), then Backup Codes, then 2FA Enabled. In Dashboard, tap 2FA: the Disable dialog, then 2FA Disabled.
    - ⋮ Security Actions: Login Activity, Alerts (Dismiss), Account Recovery, Recommendations, Biometrics.
14. **Support** (Quick Services):
    - Contact cards: Contact Options sheet. Search: results, and No Results for an unknown word.
    - Categories, then FAQ Article (helpful buttons).
    - My Tickets: chips, filter, sort. Open: Detail, reply, attachment, Close dialog, then Ticket Closed. Pending: banner. Resolved: Reopen dialog.
    - Raise a Ticket: Category, Priority and Attachment sheets (the first upload shows Upload Failed, then Try Again). Back with text shows Discard Draft. Submit opens Review, then the Submit dialog, then Ticket Submitted. A subject containing "fail" leads to Submission Failed.
15. **Help & Feedback** (menu):
    - Send Feedback, Report Bug (High priority leads to Failed), Feature Request: Category sheet, Attachments sheet, Discard Draft on Back, Feedback Sent dialog, then Submitted.
    - Rate App: stars, Submit, Thank You; Maybe Later opens the dialog.
    - History: chips, then Detail.
16. **Large text:** phone Settings › Font size to maximum, then repeat steps 1, 3, 7 and 12. Check nothing is cut off.
17. **Offline:** airplane mode, then browse every tab. Nothing in preview needs the network. Turn airplane mode off afterwards.


## Fresh / Established build (2026-11-28)

### Student preview test accounts (debug preview builds only)

| Experience | Identifier | Password |
|---|---|---|
| Fresh Student | `fresh.student@samaveda.test` | `Fresh@123` |
| Established Student | `existing.student@samaveda.test` | `Existing@123` |

Where to sign in:

1. Guest Home.
2. My Journey tab › **Sign in**.
3. **Student** › **Student preview sign-in**.
4. Enter the identifier and password › **Sign in to preview**.

They also work in the Teacher and Admin preview forms. They never work in release builds: the preview service is compiled out (tested), and the release artifact check confirms both strings are absent.

### Automated

| Check | Result |
|---|---|
| `flutter analyze` | No issues |
| `flutter test` | **258 passed** (Student: the clickable audit of 971 controls in Fresh, Established and Real; 2× large text; module roots; fee payment flow; credentials) |
| Backend `npm test` | 74 / 74 |
| Release, no backend | 74.0 MB; isolation check: **0** prohibited strings |
| Release, `BACKEND=emulator` | 76.9 MB; isolation check: **0** (apart from the expected `10.0.2.2`) |
| Debug preview build | Built; installed |

### Physical phone

**Device:** Redmi Note 12 Pro+ 5G, model 22101316UP, Android 14 (API 34). `adb devices -l` and `flutter devices` both list it.

| Item | Result |
|---|---|
| Installs this batch | Two temporary direct-open builds (Fresh, Established) for screenshots, then the final build |
| Final build | `PREVIEW_AUTH=true`, signed out at launch. SHA-1 `82c08e6672fd…`, `adb install -r` → Success at 12:31:22, versionCode 2. First install time unchanged (2026-11-27 13:49:13), so data is kept. |
| Screenshots | The phone was asleep during the direct-open installs, so those captures were black and were deleted. MIUI blocks the remote wake key (INJECT_EVENTS). **Phone screenshots of both dashboards are pending the owner signing in.** |
| Interactions | Not verified yet: owner checklist below |

### Owner checklist for this build (✅ / ❌ / not tested)

1. Open the app. Guest Home (or Welcome on a first run) shows the preview badge.
2. My Journey › Sign in › Student › Student preview sign-in. Enter the Fresh credentials. Expected: Fresh Home with the welcome notice and "NEW STUDENT". *Tell me and I will capture the screen.*
3. Fresh: Progress shows "No Attendance Records Yet"; Messages shows "No Notifications Yet"; Quick Services › Certificates shows "No Certificates Yet".
4. Log Out (Home footer) and confirm. You return to the Guest entry.
5. Sign in with the Fresh identifier and a **wrong** password. Expected: "Incorrect preview password for this account."
6. Sign in with the Established credentials. Expected: Ananya Sharma Home with stats and photo. *Tell me and I will capture the screen.*
7. Established: repeat steps 2–15 of the earlier blueprint checklist above (all modules).
8. Large text and offline: steps 16–17 above.
