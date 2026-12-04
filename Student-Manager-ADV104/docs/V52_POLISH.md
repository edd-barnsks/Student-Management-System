# V5.2 — Numbered pagination and final refinement

No database upgrade is required for V5/V5.1 installations. No academic modules, grading weights or role permissions were added or changed. Use a test copy of the database before rolling out changes.

## Changes
- Shared numbered pagination: Previous, numbered pages, ellipses for distant pages, Next, active-page indicator, disabled boundary controls and exact record range. Twenty records per database page; search, term and class filters are carried in links. Empty lists do not show misleading navigation.
- Extended database paging to student accounts, teacher rosters, non-admin class lists, student attendance history, enrollment search and history, workspace search, corrections, notifications, calendar events, timetable and announcements. Removed arbitrary result limits from those full-list pages. Live search suggestions and dashboard previews retain deliberate limits.
- Admin CRUD edits/deletions preserve filters and current page. Several lists use stable ID tie-breakers.
- Gradebook and attendance edit 20 students per page; save before navigating. The PHP writer checks the exact current editable roster (including locked rows) to reject stale/truncated submissions. CSV import/export and final class submission remain class-wide. Mark this page present affects the current attendance page only. The display retrieves gradebook marks, participation and grade records for current page IDs; attendance marks likewise use current page IDs. The class-wide grade existence check stays global. Unsaved changes trigger the browser's standard leave warning. PHP authorization, CSRF, transaction and grade-locking checks remain.
- Smaller already-loaded lists use numbered local pagination. Class cards show nine per group page, eligible enrollment subject options show twelve per page (checkbox selections remain selected across pages). Printable COR and assessment breakdowns remain complete. Dropdowns, recent dashboard items and live lookup suggestions are not paginated.
- Responsive controls, consistent light/dark theme and keyboard-accessible navigation. No new dependencies.

## Verified in the build environment
- PHP lint on all PHP files; JS syntax check; prior academic, assessment, grading and attendance tests; V5.2 page-window, escaping, edge and exact roster key checks.
- Chromium synthetic HTML fixture using actual CSS/JS: 63 records, numbered navigation, last-page boundary, filtering/reset, enrollment selections preserved across pages, no mobile horizontal overflow in both themes. Not an authenticated production page test.
- No MySQL server or PDO MySQL driver was available. No live query timings, database integration, restore or role penetration test claimed.

## Local regression checklist
1. Back up V5.1 database, import into a test copy and configure the test database in config/database.php. Keep production data separate.
2. As admin, create enough fictional records for 3 pages (or use existing data); verify Previous, page 2, page 3, Next, search, edit, delete on a later page, clamping when last row deleted; check a zero-result search and invalid p query.
3. As staff, search students and move between results; select a student and page their history. Verify year and term filters, selections, existing enrollment rules and printable COR.
4. As teacher, open class roster with 21+ enrollments, gradebook page 2 and attendance page 2. Save page 2, verify page 1 unchanged. Verify locked rows are not writable; reject a stale or truncated roster, and check unsaved navigation warning. Check CSV exports/imports and class-wide final submission still cover all pages.
5. As student, verify only their published grades and attendance are visible; direct restricted routes remain denied. Confirm all grade breakdowns and COR render complete.
6. Verify announcement, notification, timetable, search and correction list pagination independently. Verify desktop/tablet/mobile and both themes.
7. Measure page load timings and EXPLAIN with realistic dataset; inspect PHP logs. Confirm backup and restore to a separate database.

## Remaining roadmap — feature freeze
- V5.2 local verification: complete all four-role integration checks, fix discovered bugs, measure query plans on real MySQL and test restore/security boundaries. Do not add indexes until measured evidence supports them.
- V6 final submission: finalize branding and accessibility, clean code, update ERD/data dictionary, README, WS101 manuscript, actual test results and defense checklist. Use least-privilege MySQL credentials for shared deployment.
