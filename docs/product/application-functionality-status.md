# SaMaVeDa — application functionality status

Updated 2026-11-28. Four categories, as required: **Operational** (works end
to end against the Firebase emulator backend; production Firebase is not
connected, decision 1), **Preview only** (synthetic data, debug builds only,
compiled out of release), **Waiting for backend** (no service or data model
yet), **Waiting for academy** (blocked on an academy decision in
`docs/academy-decisions.md`).

## Operational (backend-connected)

| Feature | Backend |
|---|---|
| Guest browsing: courses, branches (Maps), events, community, About, FAQ | bundled catalogues |
| Demo request: 5 steps, validation, duplicate-submit guard, reference, retry | `submitDemoRequest` |
| Your booking (latest request on this phone) | local storage |
| Parent sign-in by mobile number + code; not-linked state | Phone Auth, `claimGuardianAccess` |
| Teacher and admin sign-in, password reset | Email Auth |
| Session restore, expiry, disabled account, offline, sign-out | Auth + rules marker |
| Parent (D80): linked children on Dashboard, family switcher, Child Profile enrollment (course, branch, relationship), consent status | `students`, `guardianLinks` (own only; client re-checks the guardian id) |
| Admin: enquiries, admissions and status moves, students, guardians, linking, staff invites, disable account, audit log | Firestore + callable functions; fresh sign-in for privileged writes |
| Role and branch restrictions | Firestore rules (74 emulator tests) |

## Preview only (debug builds with `PREVIEW_AUTH=true`)

| Feature | Notes |
|---|---|
| Any role from Login without a backend | "Preview Mode — Synthetic Data" badge always shown |
| Teacher Experience sample (Smt. Lakshmi Devi, batches, students, reviews, chat) | Figma page `12252:6970`, D79; real teachers see the frames' empty states |
| Fresh Student / Established Student (`fresh.student@samaveda.test`, `existing.student@samaveda.test`) | Blueprint sample; not real Firebase accounts |
| Figma sample content on the owner's phone (`CONTENT_REVIEW=true`) | Faculty, testimonials, photos, contact, home claims; compiled out of store builds |

Release isolation is enforced by `tool/check_release_isolation.py` and
`tool/verify_preview_isolation.sh`.

## Waiting for backend

| Feature | Screen state |
|---|---|
| Notifications (push and in-app) | G10 empty state + pending card |
| Family Engagement Hub messaging (parent, teacher) | Empty state + pending card |
| Practice recordings and feedback | Student/teacher pending states |
| Payments, receipts, auto-pay | Student blueprint shows preview only; real accounts see no amounts |
| Teacher reports, insights, resource vault, lesson planner | Not built; entry points say "Not available yet" (reconciliation doc) |

## Waiting for academy

| Decision | Blocks | Screen state |
|---|---|---|
| 1 Firebase project and billing | Anything live | App runs against the emulator; Academy setup lists it |
| 2 Privacy, consent, retention | Consent capture, privacy text | Privacy "Not published yet"; P09 layout with disabled button |
| 3 Staff email delivery, admin 2-step | Real invitations | Invitation saved, not sent (A10) |
| 4 Student sign-in age | Real student accounts | Student access pending; preview only |
| 5 Teaching structure | Classes, schedules, attendance, teacher students, T03–T09, A14 | Teacher Schedule/Students/Messages empty states (Figma Teacher Experience); Teaching setup layout |
| Content approvals | Faculty, testimonials, gallery, contact, FAQ answers, branch addresses/hours, Veena course | Hidden in client builds; shown on the owner's review phone (D75–D77) |

Branch addresses: the Guest Figma frames and older Figma pages disagree;
client builds show locality only until the academy confirms each address
(see `guest-journey-audit.md`).

## Parent Experience (2026-11-30, D80)

| Feature | Status |
|---|---|
| Sign-in (phone + code), not-linked, disabled, expired, sign-out | Connected to local test backend (unchanged) |
| Linked children, switcher, enrollment, consent status | Connected to local test backend |
| Consent | Blocked by academy approval (decision 2); Give consent disabled |
| Today's class, attendance, progress, practice, certificates, teacher info | UI implemented; preview sample only; real accounts see empty states (needs decision 5 + backend) |
| Messages, notifications, PTM booking, leave requests | UI implemented; awaiting backend (and leave policy); preview simulates locally only |
| Fees and payments | Preview sample only; payment never runs (decision 1, D65) |
| Event registration | Closed in every build (owner decision) |
| Support contacts, FAQ answers, tickets | Awaiting academy approval / backend; real accounts reach their branch's public page |
| Settings preferences | Explain why fixed (no saved preferences); Licenses works; Sign Out works |
| Search | Works: finds Parent destinations |

## Admin portal (2026-12-01, D81)

| Function | Status |
|---|---|
| Sign-in, session restore/expiry/disable, sign-out | Connected (local emulator) |
| Home counts, pipeline, branches, recent enquiries | Connected |
| Enquiry → admission → status moves with notes | Connected; a demo request is never shown as a class |
| Students, guardians, link/unlink | Connected, synthetic records only (server enforces until decision 2) |
| Staff invite | Connected, saved not sent (decision 3) |
| Disable / re-enable account | Connected; fresh sign-in (1 h) required |
| Activity log | Connected, read-only (server-written) |
| Notifications | Awaiting backend (designed empty state) |
| Academy setup, Teaching setup | Blocked by academy decisions 1–5 / 5 |
| Admin two-step sign-in | Blocked by academy decision 3; not activated |
| Preview Admin (debug only) | Preview: every write refused, nothing saved |
