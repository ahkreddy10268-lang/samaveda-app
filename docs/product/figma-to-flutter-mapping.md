# Figma → Flutter mapping: Student

Date: 2026-11-28. Source page **"Student Experience — Product Blueprint"** (`12475:10987`), frame **"AcademyOS — Student Experience v1.0 • Product Blueprint"** (`12475:15281`), file `9q3aLFM0XFYc8Di9fMVThU`. All Flutter files are in `lib/features/student/blueprint/`; the shell is `bp_shell.dart` (`StudentShell`), entered from `lib/features/student/presentation/student_home.dart`.

## Legend

**Status:**

- **Implemented**: existing Figma frame, built faithfully in Flutter.
- **Implemented + entry added**: the frame is built, but the blueprint draws no button leading to it, so a minimal entry point was added (D66).
- **Preview-only content**: the layout is real, but its values are the blueprint's synthetic sample, shown only in debug preview builds (D65). Real builds show the module's empty or unavailable state.
- **Figma defect**: the frame contains another product's content. It is recorded, not reproduced (D68).

**Routing:** there are no named routes. Pages are pushed with `bpOpen`, and module roots open via `openModule(BpModule.x)` (`bp_modules.dart`).

**Tests:**

- `test/features/student/blueprint_modules_test.dart`:
  - every module root opens, in preview and in real mode;
  - in real mode, no sample value appears;
  - the full preview fee-payment flow.
- `test/features/role_homes_test.dart`: the Home layout and Log Out.

**Physical:** none of these frames are owner-verified on the Xiaomi yet. See `docs/qa/student-experience-validation.md`.


## Dashboard (2 frames) — `bp_home.dart`

Backend dependency: Student record, enrolment. Blocked by: Student accounts (decision 4).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Home | `12475:15282` | Screen | DashboardHome (Home tab) | Implemented; Figma defect: Nav marks Profile active; used as Home tab (D64) |
| Loading State | `12558:77066` | State variant | DashboardLoading | Implemented; preview-only content |

## Profile (5 frames) — `bp_profile.dart`

Backend dependency: Student profile read/edit. Blocked by: Editable fields (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Personal Info | `12475:15426` | Screen | PersonalInfo (Profile tab) | Implemented; preview-only content |
| Edit Info | `12558:76470` | Screen | EditInfo | Implemented; preview-only content |
| Sheet — Change Photo | `12558:76592` | Sheet | showChangePhotoSheet | Implemented; Figma defect: Figma frame body shows the Support ticket list; sheet text used only (D68) |
| Edit Success | `12558:76798` | Result screen | EditSuccess | Implemented; preview-only content |
| Dialog — Save Changes | `12558:76869` | Dialog | EditInfo._leave | Implemented; preview-only content |

## Membership (22 frames) — `bp_membership.dart`

Backend dependency: Plans, billing, payment gateway. Blocked by: Fee/plan visibility (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:15510` | Screen | MembershipOverview (state Active) | Implemented; preview-only content |
| Expiring | `12512:74016` | State variant | MembershipOverview (state Expiring) | Implemented; preview-only content |
| Expired | `12512:74166` | State variant | MembershipOverview (state Expired) | Implemented; preview-only content |
| Benefits Detail | `12512:73335` | Screen | BenefitsDetail | Implemented; preview-only content |
| Compare Plans | `12512:72164` | Screen | ComparePlans | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Upgrade Plan | `12512:72346` | Screen | UpgradePlan | Implemented; preview-only content |
| Renewal | `12503:75265` | Screen | MembershipRenewal | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Sheet — Select Duration | `12512:74316` | Sheet | MembershipRenewal._duration | Implemented; preview-only content |
| Payment Method | `12512:72493` | Screen | MembershipPayment | Implemented; preview-only content |
| Sheet — Payment Method | `12512:73816` | Sheet | showPaymentMethodSheet (bp_payment.dart) | Implemented; preview-only content |
| Sheet — Apply Coupon | `12512:73907` | Sheet | showCouponSheet (bp_payment.dart) | Implemented; preview-only content |
| Payment Processing | `12512:72648` | Result screen | PaymentProcessing (bp_payment.dart) | Implemented; preview-only content |
| Payment Success | `12512:72764` | Result screen | MembershipPaymentResult(success) | Implemented; preview-only content |
| Payment Failed | `12512:72887` | Result screen | MembershipPaymentResult(failed) | Implemented; preview-only content |
| Invoice Detail | `12512:73195` | Screen | InvoiceDetail | Implemented; preview-only content |
| Receipt Viewer | `12512:73487` | Screen | ReceiptViewer | Implemented; preview-only content |
| Sheet — Share Invoice | `12512:74368` | Sheet | showShareSheet (bp_payment.dart) | Implemented; preview-only content |
| History | `12512:73033` | Screen | MembershipHistory | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Dialog — Confirm Renewal | `12512:73639` | Dialog | MembershipPayment._pay | Implemented; preview-only content |
| Dialog — Confirm Upgrade | `12512:73698` | Dialog | UpgradePlan | Implemented; preview-only content |
| Dialog — Cancel Renewal | `12512:73757` | Dialog | MembershipRenewal._toggleAuto | Implemented; preview-only content |
| No Membership | `12558:77248` | State variant | MembershipOverview (state None / real build) | Implemented; preview-only content |

## Attendance (17 frames) — `bp_attendance.dart`

Backend dependency: Classes, attendance marking, leave workflow. Blocked by: Attendance & leave policy (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:15596` | Screen | AttendanceOverview (Progress tab) | Implemented; preview-only content |
| Day Detail | `12516:84760` | Screen | DayDetail | Implemented; preview-only content |
| History | `12516:84903` | Screen | AttendanceHistory | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Analytics | `12516:85092` | Screen | AttendanceAnalytics | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Leave Request | `12516:85271` | Screen | LeaveRequest | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Leave Confirmation | `12516:85402` | Result screen | LeaveConfirmation | Implemented; preview-only content |
| Leave History | `12516:85528` | Screen | LeaveHistory | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Session Detail | `12516:86076` | Screen | SessionDetail | Implemented; preview-only content |
| Week View | `12516:86292` | Screen | AttendanceWeekView (Schedule tab) | Implemented; preview-only content |
| Dialog — Warning | `12516:86477` | Dialog | AttendanceOverview._warn | Implemented; preview-only content |
| Policy | `12516:86508` | Screen | AttendancePolicy | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Empty State | `12516:86638` | State variant | AttendanceEmpty | Implemented; preview-only content |
| Sheet — Select Month | `12516:86964` | Sheet | showSelectMonthSheet | Implemented; preview-only content |
| Sheet — Session Summary | `12516:87166` | Sheet | showSessionSummarySheet | Implemented; preview-only content |
| Dialog — Cancel Leave | `12516:87353` | Dialog | LeaveHistory._cancel | Implemented; preview-only content |
| Dialog — Session Info | `12516:87524` | Dialog | _monthSummary | Implemented; preview-only content |
| Course Detail | `12516:87710` | Screen | CourseAttendance | Implemented; preview-only content |

## Fees (15 frames) — `bp_fees.dart`

Backend dependency: Fee ledger, payment gateway. Blocked by: Fee visibility, payments in app (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:15783` | Screen | FeeStatus (state Normal) | Implemented; preview-only content |
| Overdue | `12514:73881` | State variant | FeeStatus (state Overdue) | Implemented; preview-only content |
| Partially Paid | `12520:73551` | State variant | FeeStatus (state Partial) | Implemented; preview-only content |
| Pending Payment | `12520:73862` | State variant | FeeStatus (state Pending) | Implemented; preview-only content |
| No Outstanding | `12514:74062` | State variant | FeeStatus (state Cleared) | Implemented; preview-only content |
| Payment Detail | `12514:72885` | Screen | PaymentDetail | Implemented; preview-only content |
| Payment History | `12514:73035` | Screen | PaymentHistory | Implemented; preview-only content |
| Installment Schedule | `12514:73215` | Screen | InstallmentSchedule | Implemented; preview-only content |
| Payment Review | `12514:73485` | Screen | PaymentReview | Implemented; preview-only content |
| Payment Processing | `12520:73734` | Result screen | PaymentProcessing (bp_payment.dart) | Implemented; preview-only content |
| Payment Success | `12514:73626` | Result screen | FeePaymentResult(success) | Implemented; preview-only content |
| Payment Failed | `12514:73751` | Result screen | FeePaymentResult(failed) | Implemented; preview-only content |
| Dialog — Confirm Payment | `12514:74229` | Dialog | PaymentReview._pay | Implemented; preview-only content |
| Sheet — Filter History | `12514:74351` | Sheet | PaymentHistory._filterSheet | Implemented; preview-only content |
| Sheet — Download Receipt | `12514:74410` | Sheet | showShareSheet(receiptActions) | Implemented; preview-only content |

## Certificates (14 frames) — `bp_certificates.dart`

Backend dependency: Certificate issuing + verification. Blocked by: Certificate criteria (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:15875` | Screen | Overview | Implemented; preview-only content |
| Detail | `12503:74825` | Screen | Detail | Implemented; preview-only content |
| Preview | `12515:76763` | Screen | Preview | Implemented; preview-only content |
| Sheet — Download | `12515:76806` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Download Success | `12515:76856` | Result screen | DownloadSuccess | Implemented; preview-only content |
| Sheet — Share | `12515:76975` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Share Success | `12515:77026` | Result screen | ShareSuccess | Implemented; preview-only content |
| Sheet — Actions | `12515:77145` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Filters | `12515:77207` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Verification | `12515:77481` | Screen | Verification | Implemented; preview-only content |
| Verification Failed | `12515:77527` | State variant | VerificationFailed | Implemented; preview-only content |
| Verification Expired | `12515:77563` | State variant | VerificationExpired | Implemented; preview-only content |
| Search | `12515:77601` | Screen | Search | Implemented; preview-only content |
| Empty State | `12515:77735` | State variant | EmptyState | Implemented; preview-only content |

## Achievements (11 frames) — `bp_certificates.dart`

Backend dependency: Badge/milestone rules. Blocked by: Whether badges exist (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:15959` | Screen | Overview | Implemented; preview-only content |
| Detail | `12519:73309` | Screen | Detail | Implemented; preview-only content |
| Badge Preview | `12519:73469` | Screen | BadgePreview | Implemented; preview-only content |
| Milestone Detail | `12519:73599` | Screen | MilestoneDetail | Implemented; preview-only content |
| Timeline | `12523:73935` | Screen | Timeline | Implemented; preview-only content |
| Search | `12523:74129` | Screen | Search | Implemented; preview-only content |
| Celebration | `12523:74298` | Result screen | Celebration | Implemented; preview-only content |
| Sheet — Actions | `12523:74388` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Filters | `12523:74564` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Share | `12523:74760` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Shared Success | `12523:75002` | Result screen | SharedSuccess | Implemented; preview-only content |

## Downloads (21 frames) — `bp_downloads.dart`

Backend dependency: Published lesson content, file storage. Blocked by: —.

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:16147` | Screen | Overview | Implemented; preview-only content |
| Resource Viewer | `12503:75127` | Screen | ResourceViewer | Implemented; preview-only content |
| Resource Detail | `12549:4434` | Screen | ResourceDetail | Implemented; preview-only content |
| Progress | `12549:76149` | Screen | Progress | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Failed | `12549:76328` | Result screen | Failed | Implemented; preview-only content |
| Empty State | `12549:76412` | State variant | EmptyState | Implemented; preview-only content |
| No Results | `12549:76443` | State variant | NoResults | Implemented; preview-only content |
| Offline Library | `12549:76622` | Screen | OfflineLibrary | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Sheet — Filters | `12549:76799` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Sort | `12549:76869` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Resource Actions | `12549:76924` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Delete | `12549:76985` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Cancel | `12549:77045` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Storage Warning | `12549:77105` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Resource Unavailable | `12549:77165` | Screen | ResourceUnavailable | Implemented; preview-only content |
| Queue | `12549:77208` | Screen | Queue | Implemented; preview-only content + entry added (⋮ menu, D66) |
| Storage Full | `12556:4860` | Screen | StorageFull | Implemented; preview-only content |
| Sheet — Share Resource | `12556:4932` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Confirm Download | `12556:4983` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Retry | `12556:5038` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Audio Preview | `12556:5093` | Screen | AudioPreview | Implemented; preview-only content |

## Notifications (4 frames) — `bp_notifications.dart`

Backend dependency: FCM + inbox. Blocked by: —.

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Center | `12558:76202` | Screen | Center | Implemented; preview-only content |
| Empty State | `12558:76326` | State variant | EmptyState | Implemented; preview-only content |
| Detail | `12558:76396` | Screen | Detail | Implemented; preview-only content |
| Dialog — Mark All Read | `12558:77006` | Dialog | sheet/dialog function in module file | Implemented; Figma defect: Dialog drawn over a Membership screen; shown over Notifications (D68) |

## Settings (20 frames) — `bp_settings.dart`

Backend dependency: Preference storage, account deletion. Blocked by: —.

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Main | `12475:16241` | Screen | Main | Implemented |
| Notification Preferences | `12475:16356` | Screen | NotificationPreferences | Implemented |
| Privacy | `12527:74175` | Screen | Privacy | Implemented |
| Accessibility | `12527:74345` | Screen | Accessibility | Implemented |
| Storage Management | `12527:74643` | Screen | StorageManagement | Implemented |
| About Saamaveda | `12527:74817` | Screen | AboutSaamaveda | Implemented |
| Connected Devices | `12527:74987` | Screen | ConnectedDevices | Implemented |
| Sheet — Language | `12527:75144` | Sheet | sheet/dialog function in module file | Implemented |
| Sheet — Appearance | `12527:75244` | Sheet | sheet/dialog function in module file | Implemented |
| Sheet — Timezone | `12527:75334` | Sheet | sheet/dialog function in module file | Implemented |
| Dialog — Confirm Logout | `12527:75555` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Delete Account | `12527:75740` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Remove Device | `12527:75925` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Sign Out All | `12527:76110` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Clear Cache | `12527:76295` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Discard Changes | `12527:76480` | Dialog | sheet/dialog function in module file | Implemented |
| Dialog — Reset Preferences | `12527:76665` | Dialog | sheet/dialog function in module file | Implemented |
| Saved Confirmation | `12527:76996` | Result screen | SavedConfirmation | Implemented |
| Account Deleted | `12527:77116` | Result screen | AccountDeleted | Implemented |
| Sign Out All Success | `12538:78106` | Result screen | SignOutAllSuccess | Implemented |

## Security (27 frames) — `bp_settings.dart`

Backend dependency: Student auth model (2FA, devices). Blocked by: Student sign-in (decision 4).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Overview | `12475:16456` | Screen | Overview | Implemented; preview-only content |
| Change Password | `12527:74500` | Screen | ChangePassword | Implemented; preview-only content |
| Password Success | `12532:74803` | Result screen | PasswordSuccess | Implemented; preview-only content |
| Password Error | `12532:74919` | State variant | PasswordError | Implemented; preview-only content |
| Password Strength | `12532:75076` | State variant | PasswordStrength | Implemented; preview-only content |
| 2FA Setup | `12536:74918` | Screen | TwofactorSetup | Implemented; preview-only content |
| 2FA Verify | `12536:75064` | Screen | TwofactorVerify | Implemented; preview-only content |
| 2FA Backup Codes | `12536:75191` | Screen | TwofactorBackupCodes | Implemented; preview-only content |
| 2FA Success | `12536:75322` | Result screen | TwofactorSuccess | Implemented; preview-only content |
| Login Activity | `12538:75068` | Screen | LoginActivity | Implemented; preview-only content |
| Alerts | `12538:75237` | Screen | Alerts | Implemented; preview-only content |
| Session Detail | `12538:75392` | Screen | SessionDetail | Implemented; preview-only content |
| Account Recovery | `12538:75573` | Screen | AccountRecovery | Implemented; preview-only content |
| Biometric Setup | `12538:75715` | Screen | BiometricSetup | Implemented; preview-only content |
| Recommendations | `12538:75847` | Screen | Recommendations | Implemented; preview-only content |
| Dialog — Disable 2FA | `12538:76355` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Password Confirm | `12538:76514` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dashboard Complete | `12538:77748` | State variant | DashboardComplete | Implemented; preview-only content |
| 2FA Verify Failed | `12538:77972` | State variant | TwofactorVerifyFailed | Implemented; preview-only content |
| Device Removed | `12538:78233` | Result screen | DeviceRemoved | Implemented; preview-only content |
| Forgot Password | `12538:77250` | Screen | ForgotPassword | Implemented; preview-only content |
| Reset Link Sent | `12538:77370` | Result screen | ResetLinkSent | Implemented; preview-only content |
| 2FA Disabled | `12538:77490` | Result screen | TwofactorDisabled | Implemented; preview-only content |
| Rename Device | `12538:77608` | Screen | RenameDevice | Implemented; preview-only content |
| Sheet — Verification Method | `12538:76689` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Device Actions | `12538:76844` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Security Actions | `12538:76999` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |

## Support (29 frames) — `bp_support.dart`

Backend dependency: Ticketing service. Blocked by: Support channel & contacts (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Center | `12475:16068` | Screen | Center | Implemented; preview-only content |
| FAQ Categories | `12526:87845` | Screen | FaqCategories | Implemented; preview-only content |
| FAQ Article | `12526:86908` | Screen | FaqArticle | Implemented; preview-only content |
| Search Results | `12526:87045` | Screen | SearchResults | Implemented; preview-only content |
| No Results | `12526:87559` | State variant | NoResults | Implemented; preview-only content |
| Raise Ticket | `12503:74979` | Screen | RaiseTicket | Implemented; preview-only content |
| My Tickets | `12526:86733` | Screen | MyTickets | Implemented; preview-only content |
| No Tickets | `12526:87498` | State variant | NoTickets | Implemented; preview-only content |
| Ticket Detail | `12526:86850` | Screen | TicketDetail | Implemented; preview-only content |
| Ticket Pending | `12526:89445` | State variant | TicketPending | Implemented; Figma defect: Thread is another product (Julian V., JS sandbox); shows ticket #TKT-1042 (D68) |
| Ticket Resolved | `12526:87733` | State variant | TicketResolved | Implemented; preview-only content |
| Ticket Reply | `12526:89230` | State variant | TicketReply | Implemented; Figma defect: Thread is another product (403 restricted); shows ticket #TKT-1042 (D68) |
| Attachment Preview | `12526:87808` | Screen | AttachmentPreview | Implemented; preview-only content |
| Ticket Submitted | `12526:86973` | Result screen | TicketSubmitted | Implemented; preview-only content |
| Ticket Failed | `12526:87015` | Result screen | TicketFailed | Implemented; preview-only content |
| Contact Support | `12526:87645` | Screen | ContactSupport | Implemented; preview-only content |
| Sheet — Priority | `12526:89341` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Contact Options | `12526:89389` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Review Ticket | `12541:75238` | Screen | ReviewTicket | Implemented; preview-only content |
| Ticket Closed | `12541:75304` | Result screen | TicketClosed | Implemented; preview-only content |
| Dialog — Upload Failed | `12542:75397` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Submit Ticket | `12542:75585` | Dialog | sheet/dialog function in module file | Implemented; Figma defect: Background is another product (Enrollment Portal 403); dialog text only (D68) |
| Dialog — Close Ticket | `12542:75626` | Dialog | sheet/dialog function in module file | Implemented; Figma defect: Background is another product (database migration); dialog text only (D68) |
| Dialog — Reopen Ticket | `12542:75664` | Dialog | sheet/dialog function in module file | Implemented; Figma defect: Background is another product (sandbox credentials); dialog text only (D68) |
| Dialog — Discard Draft | `12542:75699` | Dialog | sheet/dialog function in module file | Implemented; Figma defect: Background is another product (smart contracts); dialog text only (D68) |
| Sheet — Category | `12542:75951` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Filter Tickets | `12542:76056` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Sort Tickets | `12542:76164` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Attachments | `12542:76257` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |

## Feedback (16 frames) — `bp_support.dart`

Backend dependency: Feedback store. Blocked by: Feedback collection (academy).

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Help & Feedback | `12475:16533` | Screen | HelpAndFeedback | Implemented; preview-only content |
| Send Feedback | `12550:89004` | Screen | SendFeedback | Implemented; preview-only content |
| Report Bug | `12550:89158` | Screen | ReportBug | Implemented; preview-only content |
| Feature Request | `12550:89314` | Screen | FeatureRequest | Implemented; preview-only content |
| Submitted | `12550:89456` | Result screen | Submitted | Implemented; preview-only content |
| Failed | `12550:89500` | Result screen | Failed | Implemented; preview-only content |
| Rate App | `12550:91822` | Screen | RateApp | Implemented; preview-only content |
| Rating Thank You | `12550:91941` | Result screen | RatingThankYou | Implemented; preview-only content |
| History | `12550:91984` | Screen | History | Implemented; preview-only content |
| Detail | `12550:92100` | Screen | Detail | Implemented; preview-only content |
| Empty State | `12550:92400` | State variant | EmptyState | Implemented; preview-only content |
| Sheet — Category | `12550:92733` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Sheet — Attachments | `12550:92808` | Sheet | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Discard Draft | `12550:92864` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Rate Later | `12550:92910` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |
| Dialog — Submitted | `12550:92958` | Dialog | sheet/dialog function in module file | Implemented; preview-only content |

## States (6 frames) — `bp_states.dart`

Backend dependency: —. Blocked by: —.

| Frame | Node | Type | Flutter | Status |
|---|---|---|---|---|
| Filter Sheet | `12516:86226` | Screen | AttendanceHistory._filterSheet (bp_attendance.dart) | Implemented |
| Empty States Collection | `12475:16620` | State variant | BpEmpty in each module (bp_kit.dart) | Implemented |
| Success States Collection | `12475:16685` | State variant | BpResultView in each module (bp_kit.dart) | Implemented |
| Network Error | `12558:76704` | State variant | NetworkErrorState | Implemented |
| Session Expired | `12558:76773` | State variant | SessionExpiredState | Implemented |
| List Loading | `12558:77318` | State variant | ListLoadingState | Implemented |

## Totals

- Frames: **209** (all accounted for).
- Screen: 87
- State variant: 30
- Sheet: 33
- Result screen: 27
- Dialog: 32
- Unique screens (Screen + Result screen): **114**. The rest are sheets, dialogs and state variants of those screens.
- Preview-only switches (D67):
  - "Preview state" chips on Membership (4 states), Fee Status (5), Certificate Verification (3) and Security (Overview / Dashboard Complete);
  - Offline Library's storage menu;
  - "Preview: shared states" on Home.

## Navigation (D64)

The blueprint draws a bottom nav (`nav-bar`, variants `role=student, activeTab=…`) but no prototype links, and it marks which tab is active only for Profile (about 120 frames) and Progress (Attendance). The tab roots are mapped from the section titles:

| Tab | Screen |
|---|---|
| Home | `Dashboard / Home` |
| Progress | `Attendance / Overview` |
| Schedule | `Attendance / Week View` |
| Messages | `Notifications / Center` |
| Profile | `Profile / Personal Info` |

Design query: should Home and Profile be different screens? The blueprint names the hub "Home" but marks Profile active on it.

## Entry screens (part B)

| Screen | Figma source | Flutter | Status |
|---|---|---|---|
| Splash, Onboarding 1–3 | Guest `12652:20627–20702`, final User flow `12105:70448–70512` | `lib/features/onboarding/` | Existing design, implemented (earlier batch) |
| Sign-in chooser | Product Blueprint v2 G01 `12703:1564` | `SignInScreen` (`sign_in_screens.dart`) | G01 layout kept; rows extended to Student / Parent / Teacher / Admin / Guest for the requested role entry |
| Parent sign-in, Verify code | G02 `12703:1606`, G03 `12703:1626` | `PhoneSignInScreen` | Existing design |
| Staff sign-in | G04 `12703:1647` | `StaffSignInScreen` (title per role) | Existing design |
| Not linked, Disabled, Session expired, Offline | G05–G08 `12703:1673–1727` | `SessionGate` / `AccountStatusScreen` | Existing design |
| Welcome | none in Figma | `WelcomeScreen` | **New design**, needs owner approval (frame `12738:1542`) |
| Activation guides, Student access | none in Figma | `ActivationGuideScreen`, `StudentAccessScreen` | **New design**, needs owner approval (`12738:1623`, `12738:1663`, `12741:1723`, `12741:1751`) |


## Fresh and Established experiences (D70)

Every frame above renders in both preview experiences.

**History-based frames** show their Figma empty-state frame in Fresh:

| Module | Frame shown in Fresh |
|---|---|
| Attendance | `Attendance / Empty State` `12516:86638` |
| Notifications | `Notifications / Empty State` `12558:76326` |
| Certificates | `Certificates / Empty State` `12515:77735` |
| Achievements | Empty state (States collection `12475:16620`) |
| Downloads | `Downloads / Empty State` `12549:76412` |
| Support | `Support / No Tickets` `12526:87498` |
| Feedback | `Feedback / Empty State` `12550:92400` |

**Real accounts** show the same empty states. Sample-only frames (payments, verification, security) say "Not available yet" when acted on.

**Tests:** `test/features/student/clickable_audit_test.dart` (971 controls across the three experiences, plus a 2× large-text check).

## Guest (original page `12215:14251`, 2026-11-28)

| Frame | Node | Flutter |
|---|---|---|
| splash, onboarding-1/2/3 | `12652:20627/20650/20676/20702` | `lib/features/onboarding/` |
| home | `12652:20730` | `lib/features/guest_home/presentation/guest_home_screen.dart` |
| courses, course-detail(s), search-empty | `12652:20822/20904/21028/21099/20982` | `lib/features/courses/presentation/` |
| course-detail veena | `12652:21170` | not built (course not approved) |
| faculty, faculty-profile | `12652:21241/21304` | `lib/features/faculty/presentation/faculty_screen.dart` |
| branches, branch-detail | `12652:21372/21451` | `lib/features/branches/presentation/` |
| gallery | `12652:21501` | `AcademyMomentsScreen` (`lib/features/guest/screens/guest_info_screens.dart`) |
| community, event-detail | `12652:21543/21607` | `community_screen.dart`, `event_detail_screen.dart` |
| registration-success | `12652:21685` | not built (no registration) |
| about, testimonials, contact, faq, privacy-terms | `12652:21727/21776/21834/21903/21976` | `about_screen.dart`, `guest_info_screens.dart` |
| demo-booking, review, success, manage, whatsapp | `12652:22023/22267/22100/22163/22223` | `lib/features/booking/presentation/` |
| my-journey, locked learning/schedule | `12652:22343/22404/22459` | `my_journey_screen.dart`, `locked_feature_screen.dart` |
| enrollment-preview | `12652:22490` | not built (shows a fee) |
| loading, 404 | `12652:22589/22624` | skeletons, `NotFoundScreen` |

Theme: `AppTheme.guest()` via `GuestTheme` / `guestRoute` (Guest screens only).


## Role screens added 2026-11-28 (Blueprint v2, D78)

| Frame | Node | Flutter |
|---|---|---|
| G10 Notifications | `12703:1810` | `lib/features/identity/presentation/notifications_screen.dart` |
| P09 Consent (layout) | `12704:2341` | `ConsentLayoutScreen` in `lib/features/guardian/presentation/child_profile_screen.dart` |
| T02 Calendar | `12705:2528` | `_CalendarTab` in `lib/features/teacher/presentation/teacher_home.dart` |
| T05 Students | `12705:2699` | `_StudentsTab` (same file) |
| T10 Families | `12705:2973` | `_FamiliesTab` (same file) |
| T11 Insights | `12705:3049` | `TeacherInsightsScreen` (same file) |
| T12 More | `12705:3106` | `AccountTab(extra:)` in `teacher_home.dart` |
| A13 Academy setup | `12706:3588` | `AcademySetupScreen` in `lib/features/admin/presentation/admin_setup.dart` |
| A14 Teaching setup | `12706:3670` | `TeachingSetupScreen` (same file) |

## Teacher Experience page (D79, supersedes the T-rows above)

| Frame | Node | Flutter (`lib/features/teacher/blueprint/`) |
|---|---|---|
| screen-teacher-home | `12292:68482` | `TeacherDashboard` (`tp_screens.dart`) |
| screen-teacher-schedule / screen-empty-no-classes | `12292:68581` / `12292:70589` | `TodaySchedule` |
| screen-live-class | `12292:68693` | `LiveClass` |
| screen-success-attendance | `12292:70681` | `AttendanceSaved` |
| screen-student-list-overview / screen-empty-no-students | `12292:68778` / `12292:70636` | `MyStudents` |
| screen-student-profile, journey, guru-journal, readiness | `12292:68929/69190/69014/69105` | `StudentProfile` tabs |
| screen-practice-review-overview | `12292:69736` | `PracticeReviews` |
| screen-review-workspace / review-success | `12397:72155` / `12302:73357` | `ReviewWorkspace` |
| screen-assignments-overview | `12292:69893` | `Assignments` |
| screen-conversation-list / screen-messages-empty | `12401:78336` / `12429:69847` | `AllConversations` |
| screen-chat-conversation | `12401:78441` | `ChatScreen` |
| screen-profile-dashboard | `12408:69937` | `GuruWorkspace` |
| BottomNavigation (component) | `12459:392` | `TeacherShell` + `BpNavBar(entries:)` |

Data: `teacher_data.dart` (preview sample, real-account empty). Shell and
actions: `tp_shell.dart`. Shared pieces: `tp_kit.dart`.

## Parent Experience page (D80, supersedes the Family/Hub/Discover/Account shell)

| Figma frame | Node | Flutter |
|---|---|---|
| Dashboard | `12578:20015` | `ParentDashboard` (`pp_home.dart`) |
| Family Switcher / Dialog — Switch Child | `12578:20972` / `12612:80434` | `showFamily` (sheet + dialog) |
| Today Class Detail / Dialog — Join Class | `12583:77497` / `12583:77535` | `TodayClassDetail`, `joinClass` |
| Action Required Detail / Dialog — Mark Complete | `12583:77806` / `12583:77566` | `ActionRequiredDetail` |
| Sheet — Quick Actions | `12583:77745` | `showQuickActions` |
| Child Profile / Teacher Detail | `12578:20062` / `12584:77362` | `ChildProfile`, `TeacherDetail` (`pp_child.dart`) |
| Learning Progress | `12578:20111` | `LearningProgress` (`pp_learning.dart`) |
| Practice Overview / Guidance Overview | `12578:20255` / `12578:20532` | `PracticeOverview`, `GuidanceOverview` |
| Certificates | `12578:20426` | `ParentCertificates` |
| Attendance / Dialog — Request Leave | `12578:20179` / `12590:78531` | `AttendanceScreen`, `requestLeave` (`pp_schedule.dart`) |
| Dialog — Contact Teacher | `12584:78025` | `contactTeacher` (sheet) |
| Events | `12578:20341` | `ParentEvents` |
| Communication / Message Detail / Dialog — Mark All Read | `12578:20306` / `12598:78340` / `12602:78725` | `AcademyMessages`, `MessageDetail` (`pp_comms.dart`) |
| Notifications / Notification Detail | `12578:20606` / `12612:80246` | `ParentNotifications`, `NotificationDetail` |
| Fees | `12578:20381` | `ParentFees` (`pp_child.dart`) |
| Support | `12578:20664` | `ParentSupport` |
| Settings / Dialog — Sign Out | `12578:20730` / `12612:80455` | `ParentSettings`, `ppSignOut` |
| Global Search | `12578:20789` | `ParentSearch` |
| Empty / Success States | `12578:20844` / `12578:20908` | per-module `TpEmpty`; `_LeaveSubmitted` |
| Dashboard Empty / Dashboard Loading / Loading Skeleton / Error Network | `12583:77398` / `12583:77355` / `12612:3466` / `12612:3420` | `_NoChildLinked`, `ParentLoading`, `ParentNetworkError` |

Shared kit reused: `Bp` tokens, `BpButton`, `BpChips`, `BpAvatar`, `BpToggleRow`, `BpNavBar`, `showBpSheet`, `showBpDialog` (student); `TpPage`, `TpHeader`, `TpSection`, `TpEyebrow`, `TpPill`, `TpEmpty`, `TpBar`, `TpSuccess` (teacher). Two shared-kit changes: `showBpDialog` hides Cancel when its label is empty; `BpNavBar` labels scale down instead of clipping.

## Admin portal (D81)

| Frame | Node | Flutter |
|---|---|---|
| G09 Confirm password | `12703:1745` | `_PasswordDialog` (`admin_common.dart`) |
| Admin Home | `12714:1643` (A01 `12706:2861`, M01 `12708:3422`) | `_HomeTab` (`admin_shell.dart`) |
| A02 Admissions | `12722:1543` (`12706:2961`) | `AdmissionsTab`, `_EnquiryCard`, `EnquiryDetail` (`admin_admissions.dart`) |
| A03 Admission detail | `12706:3038` | `AdmissionDetail` |
| A04 People | `12722:1617` (`12706:3102`) | `PeopleTab` (`admin_people.dart`) |
| A05 Student detail | `12706:3195` | `StudentDetail` |
| A06 Add student | `12706:3248` | `StudentForm` |
| A07 Link guardian sheet | `12706:3290` | `_linkGuardian` |
| A08 Staff | `12722:1687` (`12706:3323`) | `StaffTab` (`admin_staff.dart`) |
| A09 Invite staff | `12706:3407` | `InviteStaffForm` |
| A10 Invitation saved, not sent | `12706:3451` | `InvitationSavedScreen` |
| A11 Disable account | `12706:3486` | `StaffTab._manage` |
| A12 Activity log | `12706:3559` | `ActivityLogScreen` (`admin_shell.dart`) |
| A13 Academy setup | `12706:3588` | `AcademySetupScreen` (`admin_setup.dart`) |
| A14 Teaching setup | `12706:3670` | `TeachingSetupScreen` |
| G10 Notifications (shared) | `12703:1810` | `NotificationsScreen`, from Admin More |
