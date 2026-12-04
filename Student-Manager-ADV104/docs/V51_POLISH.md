# V5.1 — Interface and performance polish

No database schema migration is needed for an existing V5 database. Existing account permissions, enrollment, attendance, grade computation, publication and locking rules are retained. Keep a backup and copy the prior database configuration if customized.

## Changes
- Consistent dashboard cards, quick actions, controls, navigation, tables and spacing; retained the individual grading interfaces. Improved light mode contrast and mobile layout.
- Mobile navigation opens as a drawer with a backdrop and Escape dismissal. Added a keyboard skip link, focus indicators, reduced-motion preference and login password visibility control.
- Theme preference is applied before styling; static asset URLs include file modification versions to avoid outdated CSS and JS.
- Admin CRUD lists, audit log, student directories and grade lists retrieve 20 matching records per page from MySQL. Search and academic term filters are preserved; other existing tables retain local filtering. The audit log is no longer restricted to the newest 500 matches.
- Gradebook display calculates attendance in one grouped query instead of two queries per student. Attendance roster rendering and gradebook CSV export batch locked enrollment lookups. Enrollment history retrieves record-protection flags in the history query. Existing write-side transactions and authorization checks remain unchanged.
- Grade detail avoids loading the full grade list. Individual database reads fetch one result rather than creating an array of all matches. Client-side filtering reuses normalized row text; gradebook input updates only the affected row; live lookup ignores stale responses.
- Corrected distinct assigned-subject count and year level display in teacher student directory. Enrollment history now also indicates protection for participation records, matching the existing deletion guard.

## Validation
PHP and JS syntax checks, existing grading/academic tests, and six attendance calculation checks. Public PHP login route returned HTTP 200. Chromium local HTTP navigation was blocked by the execution environment, and PDO MySQL/server are unavailable. No live database benchmark or authenticated browser integration is claimed.

## Local regression checklist
1. Sign in with each role; verify that navigation and permissions match V5.
2. Switch dark/light mode and reload; test navigation on mobile and desktop, including Escape.
3. Search and page through students, grade records, subjects, classes and audit records; verify filters and accurate counts.
4. Open a teacher gradebook; compare attendance with the previous version, including incomplete and all-excused attendance.
5. Edit one score, save, publish and verify the student sees only published grades. Test locked grade rejection.
6. Open attendance and confirm locked students cannot be edited. Compare exported CSV content with V5.
7. Search and enroll a demo student, test prerequisites, capacity and conflict checks. Verify deletion protection and existing historical grades.
8. Print COR and verify mobile tables scroll without shifting the entire page.

## Final roadmap (feature freeze)
- Regression test V5.1 with a copied MySQL database, then fix any issues discovered.
- Review page rendering on mobile, tablet and desktop; run keyboard and contrast checks.
- Profile realistic data using MySQL EXPLAIN and page timings; add indexes only if justified by measured query plans. Test large rosters and CSV imports.
- Verify permission boundaries, account recovery/administration procedures, backups and restore. Use a restricted DB account for shared deployment.
- Update ERD, data dictionary, setup guide, test log and WS101 manuscript; rehearse the defense.
No additional academic modules or class performance analytics are planned unless explicitly requested.
