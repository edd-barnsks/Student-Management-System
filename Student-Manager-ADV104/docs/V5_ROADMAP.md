# Development roadmap after V5

## V5 — implemented in source (local integration testing still required)
- Role-specific dashboards, grouped collapsible navigation, responsive layout, theme switch, profile photos, flash notifications, global search, server-backed live enrollment search, local table filtering/pagination, calendar, announcements and account notifications.
- Class-wide gradebook with shared exam/quiz/project definitions, score entry, CSV import/export, preview, PHP calculation, class-wide submission and locking; legacy individual grade editor remains available for non-shared periods.
- Attendance sessions and records, attendance contribution to shared grading, student attendance history.
- Course/year/semester enrollment, prior incomplete/passed/failed handling, retakes in later terms, section choices, schedule overlap checks, capacity, unit caps and admin overload approvals, printable unofficial registration.
- Subject catalog, sections, structured schedules, term policies, publication view, correction requests, login throttling, idle session expiration, indexes and foreign keys.
- Class performance analytics intentionally excluded at the user's request.

## V5.1 — integration and refinement (next priority)
- Run the migration on a backup of the actual database, test all four roles and resolve any deployment-specific problems.
- Verify actual curriculum, prerequisite and grading policy with the school. Complete structured schedules, capacities and term assignments for existing non-demo classes.
- Improve class-wide assessment management (edit/remove definitions before any scores, optional conversion of historical individual assessment rows into teacher-reviewed shared definitions, per-student shared-mode detail editor).
- Implement server-side pagination for large directories and grade lists; make load feedback more consistent (including skeleton states where async loading is used).
- Add a true staged enrollment wizard with a separate review/confirmation screen, section schedule preview, term opening/closing and withdrawal/incomplete attempt workflows.
- Add configurable attendance rules, passing marks, period weights, submission deadlines and a full grade revision history; preserve existing published snapshots during correction review.
- Review concurrency and authorization with live MySQL and authenticated browser integration tests.

## V6 — student services and reporting
- Printable semester report cards and academic transcript.
- Curriculum progress checklist and remaining-unit tracker; validated academic history and retakes.
- Expanded reports for registrar/admin, including enrollment counts by program, section and term (no class performance analytics).
- Better weekly calendar navigation, term filters, and notification preferences.

## V7 — administration, reliability and submission
- Student/staff archiving and retention policy; account recovery improvements; database backup/restore tools restricted to administrators; least-privilege database user for deployment.
- Accessibility and mobile polish, server-side performance checks, comprehensive security and regression tests.
- Updated verified ERD/data dictionary, WS101 requirements checklist, manuscript, screenshots and final demo test log.
