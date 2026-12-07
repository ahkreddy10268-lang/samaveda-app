# Parent Experience — Figma reconciliation

Source: Figma file `9q3aLFM0XFYc8Di9fMVThU`, page "Parent Experience - Product Blueprint" (`12578:15489`), frame `12578:20014` ("AcademyOS - Parent Experience v1.0", 167 screens, 15 modules). The page has **no prototype connections**; navigation follows each frame's highlighted bottom-nav tab and its button labels (D80).

Implemented frames were inspected in Figma (screenshots and text dumps). Frames that are not implemented were classified by name and module; they were not each opened.

## Totals (167 frames)

| Classification | Frames |
|---|---|
| Implemented natively | 34 |
| Equivalent (covered by an existing screen) | 12 |
| Duplicate / superseded | 3 |
| Needs academy approval / possibly unwanted | 12 |
| Blocked by backend or academy decision | 106 |
| Missing and safe to build now | 0 |

## Navigation (from the frames' active tab)

Home → Dashboard · Progress → Learning Progress (Practice, Certificates pushed) · Schedule → Attendance (Events pushed) · Communication → Academy Messages (Notifications pushed) · Profile → Child Profile (Settings, Support, Fees pushed).

Additions not in the frames, documented for review: a **MORE** link on Dashboard Quick Actions opens the Quick Actions sheet; a **Settings** icon on Child Profile (only route to Sign Out); the Dashboard weekly-insight card opens Supporting Your Child; the kept Blueprint v2 consent card/layout (`12704:2341`, Give consent disabled).

Sample corrections (preview only): Veena/Mridangam → Vocal/Keyboard; second child follows Family Switcher (Arjun Sharma, Keyboard); "Saamaveda" → "SaMaVeDa"; Hindustani reference and the named reference artist removed; Teacher Detail Qualifications omitted.

## Frames

| Module | Frame | Node | Status | Flutter / reason |
|---|---|---|---|---|
| Dashboard | Dashboard | `12578:20015` | Implemented | lib/features/guardian/blueprint/pp_home.dart ParentDashboard |
| Dashboard | Family Switcher | `12578:20972` | Implemented | lib/features/guardian/blueprint/pp_home.dart showFamily (sheet) |
| Dashboard | Insights Overview | `12578:21026` | Needs approval | Insights Overview — derived analytics claims |
| Dashboard | Family Journey | `12578:21103` | Needs approval | Family Journey — narrative of child history |
| Dashboard | Today Class Detail | `12583:77497` | Implemented | lib/features/guardian/blueprint/pp_home.dart TodayClassDetail |
| Dashboard | Dialog — Join Class | `12583:77535` | Implemented | lib/features/guardian/blueprint/pp_home.dart joinClass (join never fakes success) |
| Dashboard | Dialog — Dismiss Reminder | `12583:77551` | Needs approval | Dismiss Reminder |
| Dashboard | Sheet — Quick Actions | `12583:77745` | Implemented | lib/features/guardian/blueprint/pp_home.dart showQuickActions |
| Dashboard | Action Required Detail | `12583:77806` | Implemented | lib/features/guardian/blueprint/pp_home.dart ActionRequiredDetail |
| Dashboard | Dialog — Export Progress | `12588:77832` | Needs approval | Export Progress — data export policy |
| Dashboard | Dialog — Attendance Info | `12590:78577` | Blocked | depends on the module it belongs to |
| Dashboard | Dialog — Practice Reminder | `12594:90422` | Needs approval | Practice Reminder — parent→child messaging |
| Dashboard | Dialog — Delete Message | `12602:78705` | Needs approval | Delete Message — message retention policy |
| Dashboard | Dialog — Confirm Payment | `12605:2435` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Dashboard | Dialog — Cancel Payment | `12605:2454` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Dashboard | Dialog — Payment Success | `12605:2463` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Dashboard | Dialog — Rate Support | `12606:92552` | Needs approval | Rate Support — rating staff |
| Dashboard | Dialog — Certificate Verification | `12610:97477` | Blocked | certificate criteria and issuing not approved |
| Dashboard | Dialog — Download Certificate | `12610:97595` | Blocked | certificate criteria and issuing not approved |
| Dashboard | Dialog — Print Certificate | `12610:97698` | Blocked | certificate criteria and issuing not approved |
| Dashboard | Sheet — Notification Actions | `12612:80295` | Blocked | depends on the module it belongs to |
| Dashboard | Dialog — Clear Notifications | `12612:80323` | Blocked | depends on the module it belongs to |
| Dashboard | Dialog — Switch Child | `12612:80434` | Implemented | lib/features/guardian/blueprint/pp_home.dart showFamily › switch dialog |
| Child Profile | Child Profile | `12578:20062` | Implemented | lib/features/guardian/blueprint/pp_child.dart ChildProfile |
| Child Profile | Teacher Detail | `12584:77362` | Implemented | lib/features/guardian/blueprint/pp_child.dart TeacherDetail (Qualifications omitted — needs approval) |
| Child Profile | Branch Detail | `12584:77423` | Equivalent | Discover branch page (View on Map ›) |
| Child Profile | Milestone Detail | `12584:77670` | Blocked | teacher/milestone data needs decision 5 |
| Child Profile | Academic Summary | `12584:77721` | Equivalent | Child Profile › Academic Progress card |
| Child Profile | Academic Snapshot | `12583:77701` | Equivalent | Child Profile › Academic Progress card |
| Child Profile | Sheet — Teacher Actions | `12584:77951` | Blocked | teacher/milestone data needs decision 5 |
| Child Profile | Sheet — Branch Info | `12584:77986` | Equivalent | Discover branch page |
| Child Profile | Development Milestones | `12609:88190` | Blocked | teacher/milestone data needs decision 5 |
| Child Profile | Teacher Recommendations | `12609:88370` | Blocked | teacher/milestone data needs decision 5 |
| Learning Progress | Learning Progress | `12578:20111` | Implemented | lib/features/guardian/blueprint/pp_learning.dart LearningProgress |
| Learning Progress | Learning Goal Detail | `12584:77583` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Skill Detail | `12587:1074` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Timeline Detail | `12587:77629` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Achievement Detail | `12587:77828` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Sheet — Skill Summary | `12587:77969` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Analytics Detail | `12587:78015` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Assessment Detail | `12588:1279` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Sheet — Quick Analytics | `12588:77748` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Sheet — Timeline Actions | `12588:77798` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Dialog — Achievement Info | `12588:77859` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Dialog — View Timeline | `12588:77885` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Learning Progress | Learning Resources | `12609:87573` | Duplicate | subset of Guidance Overview › Learning Resources |
| Learning Progress | Assessment Results | `12610:96521` | Blocked | assessment criteria/rubrics not approved; needs teaching data (decision 5) |
| Attendance | Attendance | `12578:20179` | Implemented | lib/features/guardian/blueprint/pp_schedule.dart AttendanceScreen |
| Attendance | Attendance Detail | `12590:78008` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Attendance Analytics | `12590:78103` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Leave Detail | `12590:78249` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Missed Class Detail | `12590:78310` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Sheet — Attendance Filters | `12590:78444` | Equivalent | filter chips on Attendance |
| Attendance | Sheet — Attendance Summary | `12590:78478` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Sheet — Leave Actions | `12590:78500` | Blocked | attendance/leave policy not approved (decision 5) |
| Attendance | Dialog — Request Leave | `12590:78531` | Implemented | lib/features/guardian/blueprint/pp_schedule.dart requestLeave (preview only) |
| Attendance | Dialog — Cancel Leave | `12590:78563` | Blocked | attendance/leave policy not approved (decision 5) |
| Riyaz & Practice | Practice Overview | `12578:20255` | Implemented | lib/features/guardian/blueprint/pp_learning.dart PracticeOverview |
| Riyaz & Practice | Guidance Overview | `12578:20532` | Implemented | lib/features/guardian/blueprint/pp_learning.dart GuidanceOverview |
| Riyaz & Practice | Dialog — Mark Complete | `12583:77566` | Implemented | lib/features/guardian/blueprint/pp_home.dart ActionRequiredDetail › Mark Complete |
| Riyaz & Practice | Practice Calendar | `12594:88244` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice History | `12594:88499` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Detail | `12594:88724` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Assignments | `12594:88972` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Assignment Detail | `12594:89147` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Analytics | `12594:89328` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Feedback | `12594:89592` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Parent Guidance | `12594:89756` | Duplicate | duplicate of Guidance Overview |
| Riyaz & Practice | Practice Achievements | `12594:89932` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Goal Detail | `12594:90231` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Dialog — Assignment Info | `12594:90441` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Sheet — Practice Filters | `12594:90724` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Sheet — Practice Summary | `12594:90791` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Sheet — Practice Quick Actions | `12594:90855` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Sheet — Assignment Actions | `12594:90912` | Blocked | practice data needs teacher assignment (decision 5) |
| Riyaz & Practice | Practice Tip Detail | `12609:88858` | Blocked | practice data needs teacher assignment (decision 5) |
| Communication | Communication | `12578:20306` | Implemented | lib/features/guardian/blueprint/pp_comms.dart AcademyMessages |
| Communication | Dialog — Contact Teacher | `12584:78025` | Implemented | lib/features/guardian/blueprint/pp_schedule.dart contactTeacher (sheet) |
| Communication | Sheet — Progress Filters | `12587:77928` | Equivalent | filter chips on Learning Progress |
| Communication | Message Detail | `12598:78340` | Implemented | lib/features/guardian/blueprint/pp_comms.dart MessageDetail |
| Communication | Announcement Detail | `12598:78430` | Blocked | messaging backend not built |
| Communication | Attachment Viewer | `12598:78481` | Blocked | messaging backend not built |
| Communication | Sheet — Message Actions | `12602:2225` | Blocked | messaging backend not built |
| Communication | Sheet — Attachment Actions | `12602:2260` | Blocked | messaging backend not built |
| Communication | Sheet — Filter Options | `12602:2286` | Equivalent | filter chips on Messages/Notifications |
| Communication | Sheet — Conversation Options | `12602:2325` | Blocked | messaging backend not built |
| Communication | Dialog — Archive Conversation | `12602:78715` | Needs approval | Archive Conversation — retention policy |
| Communication | Dialog — Mark All Read | `12602:78725` | Implemented | lib/features/guardian/blueprint/pp_comms.dart _markAllRead |
| Communication | Dialog — Download Confirmation | `12602:78735` | Blocked | messaging backend not built |
| Communication | Sheet — Event Filters | `12599:79169` | Equivalent | filter chips on Events |
| Communication | Sheet — Payment Filter | `12605:2489` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Events | Events | `12578:20341` | Implemented | lib/features/guardian/blueprint/pp_schedule.dart ParentEvents (registration closed) |
| Events | Event Detail | `12599:2094` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Event Registration | `12599:2201` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Event Registration Success | `12599:2275` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Event Calendar | `12599:78791` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Event Gallery | `12599:78933` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Dialog — Event Registered | `12602:78750` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Dialog — Register Confirmation | `12604:2267` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Dialog — Cancel Registration | `12604:2308` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Sheet — Event Actions | `12604:78663` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Competition Detail | `12610:95529` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Events | Event Cert Detail | `12610:96731` | Blocked | event registration stays out (owner decision); event facts unconfirmed |
| Fees | Fees | `12578:20381` | Implemented | lib/features/guardian/blueprint/pp_child.dart ParentFees (preview sample; payment never runs) |
| Fees | Teacher Feedback History | `12587:77549` | Needs approval | Teacher Feedback History (filed under Fees) — teacher feedback process |
| Fees | Dialog — Teacher Feedback Detail | `12594:90471` | Needs approval | Teacher Feedback Detail (filed under Fees) |
| Fees | Fee Breakdown | `12600:78552` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Receipt Detail | `12600:78601` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Sheet — Payment Method | `12600:78776` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Payment Processing | `12600:78813` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Payment Failed | `12600:78818` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Installment Detail | `12605:2267` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Scholarship Detail | `12605:2323` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Financial Documents | `12605:2368` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Dialog — Download Receipt | `12605:2473` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Sheet — Receipt Actions | `12605:2542` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Sheet — Quick Payment | `12605:2593` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Dialog — Refund Request | `12605:2629` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Payment Success | `12605:2654` | Blocked | payments/fee policy not authorised (decision 1, D65) |
| Fees | Feedback Form | `12606:91100` | Needs approval | Feedback Form (filed under Fees) — collects parent feedback |
| Certificates | Certificates | `12578:20426` | Implemented | lib/features/guardian/blueprint/pp_learning.dart ParentCertificates |
| Certificates | Certificate Detail | `12610:95162` | Blocked | certificate criteria and issuing not approved |
| Certificates | Certificate Viewer | `12610:95468` | Blocked | certificate criteria and issuing not approved |
| Certificates | Award Detail | `12610:95695` | Blocked | certificate criteria and issuing not approved |
| Certificates | Achievement Timeline | `12610:95846` | Blocked | certificate criteria and issuing not approved |
| Certificates | Achievement Insights | `12610:96121` | Needs approval | Achievement Insights — derived analytics |
| Certificates | Badge Detail | `12610:96324` | Blocked | certificate criteria and issuing not approved |
| Certificates | Sheet — Certificate Actions | `12610:96914` | Blocked | certificate criteria and issuing not approved |
| Certificates | Sheet — Achievement Filters | `12610:97118` | Blocked | certificate criteria and issuing not approved |
| Notifications | Notifications | `12578:20606` | Implemented | lib/features/guardian/blueprint/pp_comms.dart ParentNotifications |
| Notifications | Notification Detail | `12612:80246` | Implemented | lib/features/guardian/blueprint/pp_comms.dart NotificationDetail |
| Support | Support | `12578:20664` | Implemented | lib/features/guardian/blueprint/pp_child.dart ParentSupport |
| Support | FAQ Center | `12606:90306` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Support Tickets | `12606:90477` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Ticket Detail | `12606:90684` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Create Ticket | `12606:90954` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Support History | `12606:91271` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Contact Detail | `12606:91780` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Ticket Submitted | `12606:91967` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | FAQ Detail | `12606:92101` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Dialog — Submit Ticket | `12606:92448` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Dialog — Close Ticket | `12606:92496` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Sheet — Support Actions | `12606:92610` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Sheet — Category Selection | `12606:92688` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Article Detail | `12609:87754` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | Video Guide | `12609:87888` | Blocked | contact details, FAQ answers and ticketing not approved/built |
| Support | FAQ | `12609:88033` | Duplicate | duplicate of FAQ Center |
| Settings | Settings | `12578:20730` | Implemented | lib/features/guardian/blueprint/pp_child.dart ParentSettings |
| Settings | Dialog — Sign Out | `12612:80455` | Implemented | lib/features/guardian/blueprint/pp_shell.dart ppSignOut |
| Global Search | Search | `12578:20789` | Implemented | lib/features/guardian/blueprint/pp_home.dart ParentSearch |
| Global Search | Search Results | `12602:78761` | Equivalent | ParentSearch results list |
| States | Empty States | `12578:20844` | Implemented | per-module TpEmpty in each screen (Messages, Events, Certificates, Practice, Attendance, Tickets, Search, Notifications; Fees uses the D65 wording — "No Payments Due" would be untrue) |
| States | Success States | `12578:20908` | Implemented | lib/features/guardian/blueprint/pp_schedule.dart _LeaveSubmitted (Leave Request Submitted) |
| States | Dashboard Loading | `12583:77355` | Implemented | lib/features/guardian/blueprint/pp_home.dart ParentLoading |
| States | Dashboard Empty | `12583:77398` | Implemented | lib/features/guardian/blueprint/pp_home.dart _NoChildLinked |
| States | Error Network | `12612:3420` | Implemented | lib/features/guardian/blueprint/pp_home.dart ParentNetworkError |
| States | Session Expired | `12612:3444` | Equivalent | session_gate.dart ExpiredSession → AccountStatusScreen |
| States | Loading Skeleton | `12612:3466` | Implemented | lib/features/guardian/blueprint/pp_home.dart ParentLoading |
| States | Error Permission | `12612:3512` | Equivalent | session_gate.dart UnapprovedSession/DisabledSession screens |
| Resources | Downloads Overview | `12609:89019` | Blocked | resource files not in the app |
| Resources | Audio Player | `12609:89245` | Blocked | resource files not in the app |
| Resources | Dialog — Share Resource | `12609:89532` | Blocked | resource files not in the app |
| Resources | Dialog — Download Resource | `12609:89580` | Blocked | resource files not in the app |
| Resources | Dialog — Bookmark Saved | `12609:89605` | Blocked | resource files not in the app |
| Resources | Dialog — Contact Teacher | `12609:89624` | Equivalent | contactTeacher sheet |
| Resources | Sheet — Resource Filters | `12609:89660` | Blocked | resource files not in the app |
| Resources | Dialog — Share Certificate | `12610:97335` | Blocked | certificate criteria and issuing not approved |
