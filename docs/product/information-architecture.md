# SaMaVeDa — information architecture

One product, five role shells. Each shell has a bottom nav (`bp/NavItem`,
4–5 destinations), the same page scaffold and the same vocabulary. A
signed-out person is a Guest; on sign-in `SessionGate` routes by the
server-set role claim. Screen ids refer to `complete-screen-inventory.md`.

```
Splash ─► Onboarding (first run) ─► Guest shell
                                     │  Journey › Sign in (G01)
                                     ▼
                              SessionGate (role claim)
      ┌───────────────┬───────────────┼───────────────┬───────────────┐
   Guardian        Student          Teacher        Staff/Admin     G05 not linked
  Family shell    Student shell   Teacher shell   Admin shell     G06 disabled
                  (decision 4)    (decision 5)                    G07 expired
```

## Guest (built)

| Tab | Root | Pushes |
|---|---|---|
| Home | B03 Guest Home | B05, Book demo |
| Courses | B04 Course directory | B05, B06, B07 |
| Events | B08 Events | B09 |
| Community | B10 Public Community | B09 |
| Journey | B12 My Journey | B11 About (→ GU02, GU03), B13 Locked, G01 Sign in, onboarding replay, GU01 Privacy |

Book a Free Demo Class (B14 → B15 → B16 → B17) opens over any tab. GU04
opens from course detail.

## Parent / Guardian — Family shell

| Tab | Root | Pushes |
|---|---|---|
| Family | P01 My Family (P02 empty) | P03/P04 Child profile → public course/branch, P09 consent |
| Hub | P05 Family Engagement Hub | (threads, when built) |
| Discover | P06 | Public screens |
| Account | P07 | GU01 Privacy, branches, P08 sign-out dialog |

## Student — Student shell

| Tab | Root | Pushes |
|---|---|---|
| Today | S01 | S03, Discover item |
| Practice | S02 | S03 |
| Growth | S04 | observation history |
| Discover | S05 (latest first) | Public + student-only content |
| Me | S06 | schedule/attendance, certificates (pending), privacy, sign out |

## Teacher / Guru — Teacher shell (12 confirmed modules)

| Tab | Root | Modules reached |
|---|---|---|
| Today | T01 Teacher Dashboard | T04, T08 |
| Calendar | T02 Calendar & Schedule | T03 Live Teaching Workspace → T04 Smart Attendance, T07 |
| Students | T05 Students Management | T06 Student Profile Workspace → T07 Practice Management, T08 Practice Review & Coaching, T09 Musical Growth & Assessment |
| Families | T10 Family Engagement Hub | threads |
| More | T12 Global System Experience | T11 Academy Intelligence Center, G10 notifications, Discover, privacy, sign out |

## Staff / Admin — Admin shell (mobile)

| Tab | Root | Pushes |
|---|---|---|
| Home | A01 | A13 Academy setup → A14, A12 Activity log |
| Admissions | A02 | A03 |
| People | A04 | A05 → A07 sheet, A06 |
| Staff (admin only) | A08 | A09 → A10, A11 dialog |
| More | Account, Discover, activity log, sign out | — |

Branch staff see only their branches' records (server and rules enforce
it); the Staff tab is hidden for them.

## Global system experience (every role)

G08 offline/error, loading skeletons, E empty states, G09 re-auth, G10
notifications, confirmation dialogs, toasts for completed actions, pending
cards for unopened features, test-record banners while data is synthetic.

## Entry and Student (2026-11-27, D58–D63)

```
Splash
 ├─ first run → Onboarding (3) → Welcome
 │                ├─ Sign in → Student | Parent | Teacher | Admin | Guest
 │                ├─ Activate my account → Student | Parent guide | Teacher guide | Admin guide
 │                ├─ Explore as a guest → Guest Home
 │                └─ Book a free demo class → Guest Home + booking
 └─ returning → session? role Home : Guest Home

Student Home shell
 ├─ Home: Discover (news, events, View all) · practice hero · Today (Schedule) · Musical Growth · Shortcuts (Schedule, Attendance, Certificates, Help) · bell (Notifications)
 ├─ Learning: Your course (pending) · Lessons and notes (pending) · Courses at SaMaVeDa · Our gurus
 ├─ Practice: practice timer · today and last 7 days · recent sessions · From your guru (pending)
 ├─ Growth: How it works · six areas → area detail
 └─ Me: account · Personal information · Membership and fees · Certificates and achievements · Downloads · Settings · Help and support · Privacy · Visit a branch · Sign out
```
