# V5 manual integration checklist — not yet executed on live MySQL

Use a database backup or disposable copy. Record actual result and pass/fail only after running.

| # | Test | Expected result |
|---|---|---|
| 1 | Import upgrade on V4.1 copy | All existing rows retained, new tables and view created |
| 2 | Sign in four roles | Correct dashboard and navigation |
| 3 | Student access gradebook URL | 403 |
| 4 | Teacher uses another teacher class ID | Denied |
| 5 | Staff tries grade POST | Denied |
| 6 | Search students as teacher | Only assigned student records |
| 7 | Search student by name/ID as registrar | Scoped results and selectable student |
| 8 | Create subject and sections | Same subject can be offered in two sections |
| 9 | Assign fourth distinct subject to teacher | Rejected |
| 10 | Add overlapping structured meeting | Rejected |
| 11 | Enroll student with completed prerequisite | Accepted if other constraints met |
| 12 | Unmet prerequisite | Rejected |
| 13 | Retake failed subject in later term | Allowed if eligible |
| 14 | Attempt duplicate section or passed subject | Rejected |
| 15 | Full class | Rejected |
| 16 | Exceed unit cap | Rejected without override |
| 17 | Approve overload with reason | New cap enforced |
| 18 | Conflicting selected or existing meetings | Rejected atomically |
| 19 | Missing structured schedule | Friendly validation error |
| 20 | Print COR as student | Own registrations only |
| 21 | Create shared exam, quiz and project | One assessment per class, not per student |
| 22 | Record present, late, absent, excused | Correct attendance ratio |
| 23 | Save marks before all inputs exist | Raw scores saved; overall draft pending |
| 24 | Enter points above maximum | Rejected, no partial change |
| 25 | Complete category grades and participation | PHP matches preview |
| 26 | Export/import score CSV | Round-trip succeeds; wrong header fails |
| 27 | Submit incomplete class gradebook | Rejected atomically |
| 28 | Submit completed gradebook | Locked and student notified |
| 29 | Student attempts to open draft grade | No draft scores visible |
| 30 | Staff views grade list | Published summaries only |
| 31 | Edit locked shared grades | Denied |
| 32 | Request correction and admin approves | Reopened, teacher may revise, student no longer sees draft |
| 33 | Change policy after a grade exists | Rejected |
| 34 | Save policy totaling 99% | Rejected |
| 35 | Upload executable renamed PNG | Rejected |
| 36 | Upload valid JPEG within size/dimensions | Own avatar shown |
| 37 | Repeated wrong login | Rate-limited |
| 38 | Idle session over 30 minutes | Redirect to login |
| 39 | Post invalid CSRF token | 403 |
| 40 | Switch theme/mobile navigation | Preference persists; responsive |
| 41 | Publish announcement/event | Correct audience/calendar visible |
| 42 | Student uses another student's COR ID | Own records only |
| 43 | Notification mark read | Own inbox changes only |
| 44 | Historical V4 grade details | Preserved; individual editing still available when unlocked |
| 45 | Delete enrollment with grades/attendance/marks | Blocked |
| 46 | Try importing malformed or out-of-scope CSV | Rejected with no partial writes |
| 47 | Two staff enroll last seat concurrently | At most one accepted |
| 48 | Gradebook submission races with edit | Locked grades unchanged after submission |
