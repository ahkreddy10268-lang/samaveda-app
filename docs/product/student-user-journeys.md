# Student and entry user journeys

Date: 2026-11-27. Decisions D58–D63. Screens: `docs/product/student-experience-audit.md`.

## 1. Entry: all roles

### First run

1. Splash.
2. Onboarding, 3 pages with Next, Back and Skip. Completion is saved.
3. **Welcome.**

From Welcome:

| Choice | Path |
|---|---|
| Sign in | Role chooser (`SignInScreen`) |
| Activate my account | Role chooser in activation mode |
| Explore as a guest | Guest Home |
| Book a free demo class | Guest Home with demo booking open |

"Book a Free Demo Class" on the last onboarding page skips Welcome and opens booking over Guest Home.

### Returning launch

| State | Lands on |
|---|---|
| Valid session | That role's Home. Welcome is never shown. |
| Signed out | Guest Home. "Sign in" is in My Journey. |
| Expired session | "Session expired", then Sign in again (role chooser). |
| Disabled account | "Account disabled", then OK, then Guest Home. |
| Offline at launch | The cached session is kept: a network failure never signs the person out (`_confirm`). |
| After sign-out | Guest Home, not Welcome. |

### Role chooser: Sign in

| Role | Next screen | Result |
|---|---|---|
| Student | Student access: "Student accounts aren't open yet", with Sign in as a parent, Ask at your branch, Explore as a guest | Preview builds only: "Preview as a student" opens Student Home with synthetic data |
| Parent or guardian | Parent sign-in (mobile number, then 6-digit code) | `claimGuardianAccess` links an invited guardian; unknown numbers see "This account isn't linked yet" |
| Teacher or guru | Teacher sign-in (email and password; "Set or reset your password") | Teacher Home |
| Admin or owner | Admin sign-in (same staff form) | Admin Home; privileged actions ask for the password again |
| Guest (only when opened from Welcome) | Guest Home | n/a |

### Role chooser: Activate

| Role | Activation guide | Ends at |
|---|---|---|
| Student | Same Student access screen | No self-registration |
| Parent or guardian | 1. The number is registered at admission. 2. Sign in and enter the code. 3. Children appear once linked. | "Continue with mobile number": Parent sign-in |
| Teacher or guru | 1. Invited by work email. 2. Set the password from the email link. 3. Sign in. If the email didn't arrive: Set or reset password, or ask the admin. | "Go to teacher sign-in" |
| Admin or owner | Created by the owner only; a set-password email; step-up for sensitive actions | "Go to admin sign-in" |

Builds without a backend (the default release build): every member role shows its guide with "Member sign-in is not available in this version of the app yet." No sign-in form is reachable.

## 2. Student journeys (preview builds until decision 4)

| # | Persona or goal | Steps | What they see |
|---|---|---|---|
| S1 | New student, first day | Home → "Start practice" → Practice timer → Start → Finish and save | A real timed session saved on the phone; today's minutes update |
| S2 | Daily return | Home: Discover (news, events) → Today card → Schedule | This week's real dates; "No classes published yet" |
| S3 | Accessing practice | Practice tab | Timer and recent sessions; "Practice from your guru" and "Send your practice" pending |
| S4 | Checking Musical Growth | Growth tab → Shruti | The meaning of the area; "No observations yet"; no score anywhere |
| S5 | No class assignment yet | Learning tab | "Your course" and "Lessons and notes" pending; academy courses and gurus browsable |
| S6 | Fees question | Me → Membership and fees | Pending state; "Contact your branch". No amounts, no payment |
| S7 | Certificates | Home shortcut or Me → Certificates and achievements | Empty state |
| S8 | Needs help | Home shortcut "Help" or Me → Help and support | Branch contact and About; support requests and feedback pending |
| S9 | Notifications | Home bell | Empty state → "See academy news" (Discover) |
| S10 | Settings | Me → Settings | Text size and animations follow the phone; notification preferences pending; privacy and terms |
| S11 | Sign out | Me → Sign out → confirm | Guest Home |
| S12 | Large text | Any tab at 2× | Content wraps; no overflow (tested at 320 dp) |

Back behaviour:

- Every pushed page has a visible back button, and Android Back works.
- Android Back on a non-Home tab returns to Home, then leaves the app (`RoleShell`).

## Blueprint Student: Fresh and Established (2026-11-28)

**Sign in, using either path:**

- My Journey › Sign in › Student › "Student preview sign-in" › Student sign-in form.
- Any preview sign-in form.

| Account | Credentials | Lands on |
|---|---|---|
| Fresh | `fresh.student@samaveda.test` / `Fresh@123` | Fresh Home: welcome notice; Progress and Messages empty; Certificates, Achievements and Downloads show their empty states |
| Established | `existing.student@samaveda.test` / `Existing@123` | Established Home: the blueprint sample across all modules |

- **Debug preview only.** A wrong password shows "Incorrect preview password for this account."
- **Log Out** (Home footer or Settings) returns to the Guest entry flow.
- **Navigation** is identical in both: Home · Progress · Schedule · Messages · Profile. The full per-module paths are in `docs/qa/student-experience-validation.md`.
