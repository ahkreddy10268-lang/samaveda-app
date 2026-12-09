# Teacher Experience — 251-frame reconciliation

Figma page **Teacher Experience** (`12252:6970`), file `9q3aLFM0XFYc8Di9fMVThU`.
Inventory taken 2026-11-28 with the Figma plugin API: every phone-sized frame
(≈402 wide) inside the page's 15 sections. Count: **251**. The page also holds
two components (`StatusIndicator` `12456:1838`, `BottomNavigation`
`12459:392`); the bottom navigation is implemented as the Teacher tab bar.

Owner instruction (2026-11-28): use the exact screens from this page. They
supersede the Blueprint v2 teacher tabs (T01–T12, D78) for the Teacher app;
see D79. Implementation: `lib/features/teacher/blueprint/`.

How sample content is handled: the frames print a full sample (Smt. Lakshmi
Devi, named students, batches, ratings). It is shown **only in debug preview
builds** (`TeacherData.preview`), compiled out of release builds and checked
by `tool/check_release_isolation.py`. Real teacher accounts see the frames'
own empty states. Corrections to the sample for the confirmed scope: "Veena"
batches/filters read "Violin" (three courses only) and "Hindustani Classical"
reads "Carnatic"; Review Workspace swara names follow Carnatic usage.

Evidence column: *Viewed and compared* = frame screenshot inspected and the
Flutter screen checked against it (emulator screenshots in
`docs/qa/full-application-screens/emulator/t*.png`); *Behaviour tested* =
covered by widget tests; *Name and section* = classified from its name and
section only, not opened frame by frame.

## Totals

| Classification | Frames |
|---|---|
| Implemented and equivalent | 18 |
| Implemented and equivalent (state inside a built screen) | 11 |
| Superseded or duplicated | 16 |
| Missing and genuinely required | 0 |
| Blocked: academy decision or unavailable teaching data | 133 |
| Obsolete, contradictory or needs academy approval | 73 |
| **Total** | **251** |

No frame is classed *Missing and genuinely required*: every frame not built
needs teaching data, a backend, or an academy approval first. The real-account
entry points to those flows show the frames' empty states or an explicit
"Not available yet" message (no dead buttons).

## Every frame

| Section | Frame | Node | Flutter | Status | Reason / evidence |
|---|---|---|---|---|---|
| Teacher Workspace | screen-teacher-home | `12292:68482` | `TeacherDashboard` (Dashboard tab) | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-teacher-schedule | `12292:68581` | `TodaySchedule` (Schedule tab, preview) | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-live-class | `12292:68693` | `LiveClass` | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-student-list-overview | `12292:68778` | `MyStudents` (Students tab, preview) | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-student-profile | `12292:68929` | `StudentProfile` › Overview | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-guru-journal | `12292:69014` | `StudentProfile` › Journal | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-readiness | `12292:69105` | `StudentProfile` › Readiness | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-journey | `12292:69190` | `StudentProfile` › Progress | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-student-wellness | `12292:69268` | — | Obsolete, contradictory or needs academy approval | Student wellness tracking: sensitive data, no academy approval |
| Teacher Workspace | screen-teaching-insights | `12292:69384` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-lesson-planner | `12292:69462` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-attendance-overview | `12292:69565` | — | Superseded or duplicated | Attendance overview; attendance is taken in `LiveClass` in preview |
| Teacher Workspace | screen-practice-review-overview | `12292:69736` | `PracticeReviews` | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-assignments-overview | `12292:69893` | `Assignments` | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-communication | `12292:69992` | — | Superseded or duplicated | Same purpose as `screen-conversation-list` |
| Teacher Workspace | screen-events | `12292:70100` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-resource-vault | `12292:70175` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-teacher-reports | `12292:70315` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-teacher-profile | `12292:70408` | — | Superseded or duplicated | Same purpose as `screen-profile-dashboard` |
| Teacher Workspace | screen-teacher-search | `12292:70490` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | screen-empty-no-classes | `12292:70589` | `TodaySchedule` (real: No Classes Today) | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-empty-no-students | `12292:70636` | `MyStudents` (real: No Students Yet) | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-success-attendance | `12292:70681` | `AttendanceSaved` | Implemented and equivalent | Viewed and compared |
| Teacher Workspace | screen-success-journal | `12292:70735` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-journal-new-entry | `12292:70794` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-journal-entry-detail | `12292:70908` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-quick-lesson-summary | `12292:70999` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-end-of-day | `12292:71093` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-batch-health | `12292:71177` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-student-spotlight | `12292:71301` | — | Blocked: academy decision or unavailable teaching data | Needs real classes, students and observation records (decision 5) |
| Teacher Workspace | teacher-performance-detail | `12292:71379` | — | Obsolete, contradictory or needs academy approval | Teacher performance ratings: no approved evaluation |
| Teacher Workspace | teacher-workspace-enhanced | `12292:71488` | — | Superseded or duplicated | Variant of the teacher home |
| Assignments | screen-assignments-pending | `12295:71608` | `Assignments` › Pending segment | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Assignments | screen-assignments | `12295:72008` | — | Superseded or duplicated | Same purpose as `screen-assignments-overview` |
| Assignments | screen-assignments-completed | `12295:71708` | `Assignments` › Completed segment | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Assignments | screen-assignment-details | `12295:71808` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-review-submission | `12302:73041` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-review-success | `12302:73357` | `ReviewWorkspace` › Review Submitted (TpSuccess) | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Assignments | screen-create-assignment | `12295:72455` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-edit-assignment | `12295:72577` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-search-filters | `12387:75650` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-feedback-states-extended | `12387:75904` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-assignment-archive | `12387:76107` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-review-queue | `12387:76364` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-activity-log | `12387:76503` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-submission-comparison | `12387:76792` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Assignments | screen-assignments-error | `12429:70304` | — | Blocked: academy decision or unavailable teaching data | Assignment model and submissions backend not built; teaching structure (decision 5) |
| Attendance | screen-attendance | `12302:74085` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-edit-attendance | `12352:1609` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-session-history | `12331:74639` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-batch-filter | `12352:2610` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-date-filter | `12352:2676` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-status-filter | `12352:2745` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-teacher-filter | `12352:2813` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-sort-sessions | `12352:2899` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-present-students | `12352:2965` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-absent-students | `12352:3061` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-late-students | `12352:3130` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-attendance-search-results | `12352:3202` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-attendance-empty-search | `12352:3304` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-no-classes | `12352:3360` | `TodaySchedule` › No Classes Today | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Attendance | screen-save-failed | `12352:3426` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-attendance-offline-mode | `12352:3480` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-followup-management | `12385:69930` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-attendance-updated | `12385:70124` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-excused-recorded | `12385:70186` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-followup-created | `12385:70240` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-export-complete | `12385:70296` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-correction-history | `12385:70470` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-archived-sessions | `12385:70588` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | sheet-excused-absence | `12385:70753` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-conflict-resolution | `12385:70836` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | students-attendance-redesign | `12439:70281` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Attendance | screen-session-details | `12352:1912` | — | Blocked: academy decision or unavailable teaching data | Attendance model and attendance policy not decided (decision 5) |
| Student Management | screen-student-dashboard | `12350:75020` | — | Superseded or duplicated | Same purpose as `screen-student-profile` |
| Student Management | screen-add-student | `12357:70218` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-edit-student | `12358:70220` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-student-list | `12347:835` | — | Superseded or duplicated | Same as `screen-student-list-overview` |
| Student Management | screen-student-hub-populated | `12349:75020` | — | Superseded or duplicated | Same as `screen-student-list-overview` |
| Student Management | screen-bulk-selection | `12380:1741` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-swipe-actions | `12380:71057` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-archived-students | `12380:70122` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-student-hub-empty | `12349:75334` | `MyStudents` real empty state | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Student Management | screen-student-search-results | `12352:3556` | `MyStudents` search (filters the list) | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Student Management | screen-student-empty-search | `12352:3661` | `MyStudents` › "No students found" | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Student Management | screen-student-hub-invite | `12352:3725` | — | Obsolete, contradictory or needs academy approval | Inviting students is an admin action |
| Student Management | screen-student-offline-mode | `12352:3793` | — | Obsolete, contradictory or needs academy approval | No teacher data is loaded from the backend yet |
| Student Management | screen-loading-skeleton | `12352:3860` | — | Obsolete, contradictory or needs academy approval | No teacher data is loaded from the backend yet, so there is no loading state to show |
| Student Management | screen-error-state | `12352:4012` | — | Obsolete, contradictory or needs academy approval | No teacher data is loaded from the backend yet |
| Student Management | screen-filter-students | `12368:70229` | — | Obsolete, contradictory or needs academy approval | Filters exist as chips on `MyStudents`; sheet variant not needed |
| Student Management | screen-sort-students | `12368:70356` | — | Obsolete, contradictory or needs academy approval | Sort sheet not needed for the sample list |
| Student Management | screen-select-course | `12368:70428` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-select-batch | `12369:70583` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-assign-teacher | `12369:70663` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-student-quick-actions | `12369:70762` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-delete | `12369:70891` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-archive | `12369:70932` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-transfer | `12369:70973` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-promote | `12369:71014` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-discard | `12369:71055` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-unsaved-changes | `12369:71132` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-save-successful | `12369:71175` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-session-expired | `12369:71217` | Shared session-expired state (SessionGate, G07) | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Student Management | screen-permission-required | `12369:71259` | Shared restricted-access pattern (role gate) — teachers cannot reach admin record screens | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Student Management | screen-success-promoted | `12380:70487` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-success-transferred | `12380:70529` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-success-restored | `12380:70571` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-success-archived | `12380:70613` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Student Management | screen-success-deleted | `12380:70655` | — | Obsolete, contradictory or needs academy approval | Student record management is Admin-only by access rules; teachers do not add, edit, archive, transfer or promote records |
| Lesson Planner | screen-lesson-planner-dashboard | `12400:77877` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-plans-list | `12400:78009` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-details | `12400:78118` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-create-lesson-plan | `12400:78253` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-edit-lesson-plan | `12393:7245` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-timeline | `12393:7432` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-teaching-calendar | `12393:7599` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-analytics | `12393:7799` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-planner-empty | `12429:69768` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-planner-error | `12429:70088` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Lesson Planner | screen-lesson-plan-saved | `12429:70363` | — | Blocked: academy decision or unavailable teaching data | Lesson plans need classes and a curriculum approved by the academy |
| Messages | screen-messages-dashboard | `12401:78226` | — | Superseded or duplicated | Same purpose as `screen-conversation-list` |
| Messages | screen-conversation-list | `12401:78336` | `AllConversations` (Messages tab, preview) | Implemented and equivalent | Viewed and compared |
| Messages | screen-chat-conversation | `12401:78441` | `ChatScreen` | Implemented and equivalent | Viewed and compared |
| Messages | screen-new-conversation | `12401:78506` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-conversation-details | `12393:7922` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-announcements | `12393:8051` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-shared-media | `12393:8146` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-communication-analytics | `12393:8264` | — | Obsolete, contradictory or needs academy approval | Communication analytics: not approved |
| Messages | screen-broadcast-compose | `12425:19717` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-message-actions | `12425:19833` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-scheduled-messages | `12425:19881` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-message-search | `12425:19998` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-attachment-preview | `12425:20090` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-quick-replies | `12425:20172` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-pinned-archived | `12425:20269` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-voice-recorder | `12425:20360` | — | Obsolete, contradictory or needs academy approval | Voice messages: no recording/storage approval |
| Messages | screen-messages-empty | `12429:69847` | `AllConversations` (real: No Messages Yet) | Implemented and equivalent | Viewed and compared |
| Messages | screen-messages-error | `12429:70142` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Messages | screen-message-sent | `12429:70417` | — | Blocked: academy decision or unavailable teaching data | Messaging backend not built (Family Engagement Hub) |
| Notifications | screen-notifications-dashboard | `12402:69804` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-center | `12402:69904` | — | Superseded or duplicated | Covered by the shared Notifications screen (G10) |
| Notifications | screen-notification-detail | `12402:70029` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-action-center | `12402:70148` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-academy-announcements | `12402:70262` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-smart-alerts | `12402:70348` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-history | `12402:70450` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-analytics | `12402:70551` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-attendance-alert-detail | `12415:73237` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-assignment-alert-detail | `12415:73372` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-parent-message-detail | `12415:73496` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-search | `12415:73641` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-bulk-actions | `12415:73786` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Notifications | screen-notification-preferences | `12415:73932` | — | Blocked: academy decision or unavailable teaching data | Notification service not built (Firebase project, decision 1) |
| Reports | screen-reports-dashboard | `12404:69698` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-report-library | `12404:69856` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-student-progress-report | `12404:69980` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-batch-performance-report | `12404:70086` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-report-details | `12404:70210` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-custom-report-builder | `12404:70371` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-analytics-dashboard | `12404:70502` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-export-sharing | `12404:70733` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-report-filters | `12416:69815` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-kpi-drilldown | `12416:69942` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-saved-scheduled-reports | `12416:70095` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-attendance-report | `12416:70233` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-compare-view | `12416:70379` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-reports-empty | `12429:69926` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-reports-error | `12429:70196` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Reports | screen-report-generated | `12429:70471` | — | Obsolete, contradictory or needs academy approval | Reports and KPIs need approved metrics and real records |
| Resource Vault | screen-resource-vault-dashboard | `12406:69854` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-library | `12406:69999` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-details | `12406:70127` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-upload | `12406:70223` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-collections | `12406:70511` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-shared | `12406:70777` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-analytics | `12406:70958` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-vault-management | `12406:71117` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-preview-audio | `12417:69753` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-preview-pdf | `12417:69857` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-assign | `12417:69969` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-collection-detail | `12417:70075` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-category-view | `12417:70196` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-search | `12417:70383` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-activity-log | `12417:70497` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Resource Vault | screen-resource-bulk-upload | `12417:70640` | — | Blocked: academy decision or unavailable teaching data | File storage and approved teaching materials not available |
| Global Search | screen-global-search-home | `12407:73977` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-search-typing | `12419:321` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-search-results | `12407:74096` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-filtered-results | `12419:70167` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-advanced-search | `12407:74190` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-search-result-detail | `12407:74293` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-saved-searches | `12407:74406` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-quick-actions | `12407:74523` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-search-analytics | `12407:74623` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-search-preferences | `12407:74726` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Global Search | screen-no-results | `12419:516` | — | Blocked: academy decision or unavailable teaching data | Nothing to search until teaching data exists |
| Profile | screen-profile-dashboard | `12408:69937` | `GuruWorkspace` (Profile tab) | Implemented and equivalent | Viewed and compared |
| Profile | screen-personal-information | `12408:70046` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-professional-profile | `12408:70140` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-teaching-assignment | `12408:70235` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-performance-overview | `12408:70373` | — | Obsolete, contradictory or needs academy approval | Teacher performance ratings: no approved evaluation |
| Profile | screen-activity-timeline | `12408:70466` | — | Blocked: academy decision or unavailable teaching data | Activity timeline needs real audit of teacher actions |
| Profile | screen-documents-certifications | `12408:70550` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-professional-insights | `12408:70635` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-availability-schedule | `12420:72762` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-edit-profile | `12420:72870` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-settings-preferences | `12420:72953` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Profile | screen-account-management | `12420:73120` | — | Obsolete, contradictory or needs academy approval | Staff profile, credentials, ratings and availability need academy approval |
| Settings | screen-settings-dashboard | `12409:75577` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-account-settings | `12409:75734` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-notification-settings | `12409:75854` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-privacy-security | `12409:75990` | Shared Privacy and terms screen | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Settings | screen-appearance-accessibility | `12409:76232` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-integrations | `12409:76398` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-data-storage | `12409:76550` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Settings | screen-system-preferences | `12409:76710` | — | Blocked: academy decision or unavailable teaching data | Per-teacher preferences need a backend; privacy uses the shared Privacy screen |
| Dashboard | screen-dashboard-overview | `12411:71633` | — | Superseded or duplicated | Richer variant of `screen-teacher-home`; extra metrics (performance snapshot, weekly goals) are not approved data |
| Dashboard | screen-teaching-workspace | `12411:71754` | — | Superseded or duplicated | Variant of the teacher home |
| Dashboard | screen-student-performance | `12411:71861` | — | Obsolete, contradictory or needs academy approval | Analytics and task metrics need approved data |
| Dashboard | screen-task-center | `12411:71967` | — | Obsolete, contradictory or needs academy approval | Analytics and task metrics need approved data |
| Dashboard | screen-dashboard-analytics | `12411:72050` | — | Obsolete, contradictory or needs academy approval | Analytics and task metrics need approved data |
| Dashboard | screen-calendar-schedule | `12411:72146` | — | Superseded or duplicated | Same purpose as `screen-teacher-schedule` |
| Dashboard | screen-communication-hub | `12411:72244` | — | Superseded or duplicated | Same purpose as `screen-conversation-list` |
| Dashboard | screen-quick-access-hub | `12411:72328` | — | Obsolete, contradictory or needs academy approval | Analytics and task metrics need approved data |
| Events | screen-events-dashboard | `12404:70874` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-events-directory | `12404:71010` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-event-details | `12404:71165` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-create-event | `12404:71288` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-event-calendar | `12404:71487` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-participants-management | `12404:71705` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-event-analytics | `12404:71883` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-event-resources | `12404:72038` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-events-empty | `12429:70005` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-events-error | `12429:70250` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Events | screen-event-created | `12429:70525` | — | Obsolete, contradictory or needs academy approval | Event creation and participants are academy-managed; event registration rules undefined |
| Practice Reviews | screen-practice-review | `12393:7051` | — | Superseded or duplicated | Same purpose as `screen-practice-review-overview` |
| Practice Reviews | screen-practice-review-dashboard | `12397:71926` | — | Superseded or duplicated | Same purpose as `screen-practice-review-overview` |
| Practice Reviews | screen-pending-reviews | `12397:72045` | `PracticeReviews` list | Implemented and equivalent (state inside a built screen) | Behaviour tested |
| Practice Reviews | screen-review-workspace | `12397:72155` | `ReviewWorkspace` | Implemented and equivalent | Viewed and compared |
| Practice Reviews | screen-review-details | `12397:72314` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-student-review-history | `12397:72447` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-performance-analytics | `12397:72579` | — | Obsolete, contradictory or needs academy approval | Performance analytics need an approved rubric |
| Practice Reviews | screen-create-practice-review | `12397:72669` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-edit-practice-review | `12397:72791` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-submission-detail | `12424:85642` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-review-confirmation | `12424:85765` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-review-comparison | `12424:85867` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-review-templates | `12424:85980` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-batch-review | `12424:86120` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-share-review | `12424:86305` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
| Practice Reviews | screen-media-player | `12424:86411` | — | Blocked: academy decision or unavailable teaching data | Practice recordings need storage and a practice model; scoring rubric not approved |
